#include "asset.cuh"
#include "math.cuh"
#include <ImathConfig.h>
#include <algorithm>
#include <cmath>
#include <cstring>
#include <fbxsdk.h>
#include <fstream>
#undef IMATH_HOSTDEVICE
#define IMATH_HOSTDEVICE
#include <Alembic/AbcCoreOgawa/All.h>
#include <Alembic/AbcGeom/All.h>
#include <ImathMatrixAlgo.h>
#include <ranges>
#include <sstream>
#include <stdexcept>
namespace node {
    namespace {
        GeometryPose geometry_pose(const fbxsdk::FbxAMatrix& matrix, float unit_scale = 1.f) {
            auto scale      = matrix.GetS();
            auto position   = matrix.GetT();
            auto rotation   = matrix.GetQ();
            auto quaternion = make_float4(static_cast<float>(rotation[0]), static_cast<float>(rotation[1]), static_cast<float>(rotation[2]), static_cast<float>(rotation[3]));
            float length    = std::sqrt((quaternion.x * quaternion.x + quaternion.z * quaternion.z) + (quaternion.y * quaternion.y + quaternion.w * quaternion.w));
            quaternion.x /= length;
            quaternion.y /= length;
            quaternion.z /= length;
            quaternion.w /= length;
            return {make_float4(static_cast<float>(position[0]) * unit_scale, static_cast<float>(position[1]) * unit_scale, static_cast<float>(position[2]) * unit_scale, 0), quaternion, make_float4(static_cast<float>(scale[0]) * unit_scale, static_cast<float>(scale[1]) * unit_scale, static_cast<float>(scale[2]) * unit_scale, 0)};
        }
    }
    GeometryAsset::GeometryAsset(const std::filesystem::path& path) {
        if (path.extension() == ".abc") {
            Alembic::Abc::IArchive archive(Alembic::AbcCoreOgawa::ReadArchive(), path.string());
            std::vector<Alembic::Abc::IObject> objects;
            auto visit = [&](auto&& self, Alembic::Abc::IObject object) -> void {
                if (Alembic::AbcGeom::IPolyMesh::matches(object.getHeader())) objects.push_back(object);
                for (std::size_t i = 0; i < object.getNumChildren(); ++i) self(self, object.getChild(i));
            };
            visit(visit, archive.getTop());
            auto read_vertices = [](Alembic::AbcGeom::IPolyMeshSchema schema, Alembic::Abc::ISampleSelector selector, std::size_t capacity) {
                auto sample    = schema.getValue(selector);
                auto positions = sample.getPositions();
                auto indices   = sample.getFaceIndices();
                auto counts    = sample.getFaceCounts();
                auto normals   = schema.getNormalsParam();
                Alembic::AbcGeom::IN3fGeomParam::Sample normal_sample;
                if (normals.valid()) normals.getExpanded(normal_sample, selector);
                auto attributes    = schema.getArbGeomParams();
                auto* color_header = attributes.valid() ? attributes.getPropertyHeader("Cd") : nullptr;
                Alembic::AbcGeom::IC3fGeomParam colors3;
                Alembic::AbcGeom::IC4fGeomParam colors4;
                Alembic::AbcGeom::IC3fGeomParam::Sample color3;
                Alembic::AbcGeom::IC4fGeomParam::Sample color4;
                if (color_header && Alembic::AbcGeom::IC3fGeomParam::matches(*color_header)) {
                    colors3 = Alembic::AbcGeom::IC3fGeomParam(attributes, "Cd");
                    colors3.getExpanded(color3, selector);
                }
                if (color_header && Alembic::AbcGeom::IC4fGeomParam::matches(*color_header)) {
                    colors4 = Alembic::AbcGeom::IC4fGeomParam(attributes, "Cd");
                    colors4.getExpanded(color4, selector);
                }
                std::vector<pyro::MeshVertex> vertices;
                std::size_t offset = 0;
                for (std::size_t face = 0; face < counts->size(); ++face) {
                    int count = (*counts)[face];
                    for (int triangle = 0; triangle < count - 2; ++triangle) {
                        std::array<pyro::MeshVertex, 3> output{};
                        int corners[]{triangle + 2, triangle + 1, 0};
                        for (int corner = 0; corner < 3; ++corner) {
                            auto index      = (*indices)[offset + corners[corner]];
                            auto position   = (*positions)[index];
                            auto& vertex    = output[corner];
                            vertex.position = make_float4(position.x, -position.z, position.y, 1);
                            vertex.color    = make_float4(1, 1, 1, 1);
                            if (colors3.valid()) {
                                auto scope       = color3.getScope();
                                auto color_index = scope == Alembic::AbcGeom::kVertexScope || scope == Alembic::AbcGeom::kVaryingScope ? index : scope == Alembic::AbcGeom::kUniformScope ? face : scope == Alembic::AbcGeom::kConstantScope ? 0 : offset + corners[corner];
                                auto color       = (*color3.getVals())[color_index];
                                vertex.color     = make_float4(color.x, color.y, color.z, 1);
                            }
                            if (colors4.valid()) {
                                auto scope       = color4.getScope();
                                auto color_index = scope == Alembic::AbcGeom::kVertexScope || scope == Alembic::AbcGeom::kVaryingScope ? index : scope == Alembic::AbcGeom::kUniformScope ? face : scope == Alembic::AbcGeom::kConstantScope ? 0 : offset + corners[corner];
                                auto color       = (*color4.getVals())[color_index];
                                vertex.color     = make_float4(color.r, color.g, color.b, color.a);
                            }
                            if (normals.valid()) {
                                auto normal_index = normal_sample.getScope() == Alembic::AbcGeom::kVertexScope || normal_sample.getScope() == Alembic::AbcGeom::kVaryingScope ? index : normal_sample.getScope() == Alembic::AbcGeom::kUniformScope ? face : normal_sample.getScope() == Alembic::AbcGeom::kConstantScope ? 0 : offset + corners[corner];
                                auto normal       = (*normal_sample.getVals())[normal_index];
                                vertex.normal     = make_float4(normal.x, -normal.z, normal.y, 0);
                            }
                        }
                        if (!normals.valid()) {
                            float3 a      = make_float3(output[1].position.x - output[0].position.x, output[1].position.y - output[0].position.y, output[1].position.z - output[0].position.z);
                            float3 b      = make_float3(output[2].position.x - output[0].position.x, output[2].position.y - output[0].position.y, output[2].position.z - output[0].position.z);
                            float3 normal = make_float3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);
                            float length  = std::sqrt((normal.x * normal.x + normal.y * normal.y) + normal.z * normal.z);
                            for (auto& vertex : output) vertex.normal = make_float4(normal.x / length, normal.y / length, normal.z / length, 0);
                        }
                        vertices.insert(vertices.end(), output.begin(), output.end());
                    }
                    offset += count;
                }
                if (capacity) vertices.resize(capacity, vertices.back());
                return vertices;
            };
            auto read_transform = [](const Alembic::Abc::IObject& object, Alembic::Abc::ISampleSelector selector) {
                Imath::M44d matrix;
                bool animated_transform = false;
                auto parent             = object.getParent();
                while (parent.valid() && parent.getFullName() != "/") {
                    if (Alembic::AbcGeom::IXform::matches(parent.getHeader())) {
                        auto transform_schema = Alembic::AbcGeom::IXform(parent, Alembic::Abc::kWrapExisting).getSchema();
                        auto transform        = transform_schema.getValue(selector);
                        animated_transform |= !transform_schema.isConstant();
                        matrix *= transform.getMatrix();
                        if (!transform.getInheritsXforms()) break;
                    }
                    parent = parent.getParent();
                }
                auto basis = matrix;
                Imath::V3d scale, shear;
                Imath::extractAndRemoveScalingAndShear(basis, scale, shear);
                auto rotation = Imath::extractQuat(basis);
                GeometryPose pose{make_float4(static_cast<float>(matrix[3][0]), -static_cast<float>(matrix[3][2]), static_cast<float>(matrix[3][1]), 1), make_float4(static_cast<float>(rotation.v.x), -static_cast<float>(rotation.v.z), static_cast<float>(rotation.v.y), static_cast<float>(rotation.r)), make_float4(static_cast<float>(scale.x), static_cast<float>(scale.z), static_cast<float>(scale.y), 0)};
                return std::pair{pose, animated_transform};
            };
            for (const auto& object : objects) {
                auto schema           = Alembic::AbcGeom::IPolyMesh(object, Alembic::Abc::kWrapExisting).getSchema();
                auto [pose, animated] = read_transform(object, Alembic::Abc::ISampleSelector(Alembic::Abc::index_t(0)));
                GeometryMesh result;
                result.name      = object.getName();
                result.deforming = !schema.isConstant();
                result.vertices  = read_vertices(schema, Alembic::Abc::ISampleSelector(Alembic::Abc::index_t(0)), 0);
                result.rest      = animated ? compose_transform(make_float3(1, 1, 1), make_float3(0, 0, 0), make_float4(0, 0, 0, 1)) : compose_transform(make_float3(pose.scale.x, pose.scale.y, pose.scale.z), make_float3(pose.position.x, pose.position.y, pose.position.z), pose.rotation);
                meshes.push_back(std::move(result));
            }
            for (unsigned int sampling_index = 1; sampling_index < archive.getNumTimeSamplings(); ++sampling_index) {
                auto sampling   = archive.getTimeSampling(sampling_index);
                double interval = sampling->getSampleTime(1) - sampling->getSampleTime(0);
                GeometryAnimation animation;
                animation.name        = "animation" + std::to_string(sampling_index);
                animation.frame_rate  = 1.f / static_cast<float>(interval);
                animation.frame_count = static_cast<std::size_t>(archive.getMaxNumSamplesForTimeSamplingIndex(sampling_index));
                animation.duration    = static_cast<float>(animation.frame_count) / animation.frame_rate;
                animation.meshes.resize(objects.size());
                for (std::size_t mesh_index = 0; mesh_index < objects.size(); ++mesh_index) {
                    const auto& object = objects[mesh_index];
                    auto schema        = Alembic::AbcGeom::IPolyMesh(object, Alembic::Abc::kWrapExisting).getSchema();
                    bool vertices      = meshes[mesh_index].deforming && *schema.getTimeSampling() == *sampling;
                    bool transforms    = false;
                    auto parent        = object.getParent();
                    while (parent.valid() && parent.getFullName() != "/") {
                        if (Alembic::AbcGeom::IXform::matches(parent.getHeader())) {
                            auto transform_schema = Alembic::AbcGeom::IXform(parent, Alembic::Abc::kWrapExisting).getSchema();
                            transforms |= !transform_schema.isConstant() && *transform_schema.getTimeSampling() == *sampling;
                            if (!transform_schema.getValue().getInheritsXforms()) break;
                        }
                        parent = parent.getParent();
                    }
                    auto& track = animation.meshes[mesh_index];
                    if (vertices) track.vertices.reserve(animation.frame_count);
                    if (transforms) track.transforms.reserve(animation.frame_count);
                    for (std::size_t frame = 0; frame < animation.frame_count; ++frame) {
                        Alembic::Abc::ISampleSelector selector(sampling->getSampleTime(frame));
                        if (vertices) track.vertices.push_back(read_vertices(schema, selector, meshes[mesh_index].vertices.size()));
                        if (transforms) track.transforms.push_back(read_transform(object, selector).first);
                    }
                }
                animations.push_back(std::move(animation));
            }
            return;
        }
        std::unique_ptr<fbxsdk::FbxManager, void (*)(fbxsdk::FbxManager*)> manager(fbxsdk::FbxManager::Create(), [](auto* value) { value->Destroy(); });
        std::vector<fbxsdk::FbxNode*> mesh_nodes, bone_nodes;
        auto* settings = fbxsdk::FbxIOSettings::Create(manager.get(), IOSROOT);
        manager->SetIOSettings(settings);
        auto* scene    = fbxsdk::FbxScene::Create(manager.get(), "");
        auto* importer = fbxsdk::FbxImporter::Create(manager.get(), "");
        if (!importer->Initialize(path.string().c_str(), -1, settings) || !importer->Import(scene)) {
            std::string message = importer->GetStatus().GetErrorString();
            throw std::runtime_error(message);
        }
        importer->Destroy();
        fbxsdk::FbxAxisSystem::MayaZUp.DeepConvertScene(scene);
        float unit_scale = static_cast<float>(scene->GetGlobalSettings().GetSystemUnit().GetConversionFactorTo(fbxsdk::FbxSystemUnit::m));
        fbxsdk::FbxGeometryConverter converter(manager.get());
        converter.Triangulate(scene, true);
        double frame_rate = scene->GetGlobalSettings().GetTimeMode() == fbxsdk::FbxTime::eCustom ? scene->GetGlobalSettings().GetCustomFrameRate() : fbxsdk::FbxTime::GetFrameRate(scene->GetGlobalSettings().GetTimeMode());
        auto visit        = [&](auto&& self, fbxsdk::FbxNode* item) -> void {
            std::array<float, 16> rest;
            if (item->GetSkeleton() || item->GetMesh()) {
                fbxsdk::FbxAMatrix geometry;
                geometry.SetT(item->GetGeometricTranslation(fbxsdk::FbxNode::eSourcePivot));
                geometry.SetR(item->GetGeometricRotation(fbxsdk::FbxNode::eSourcePivot));
                geometry.SetS(item->GetGeometricScaling(fbxsdk::FbxNode::eSourcePivot));
                auto pose = geometry_pose(item->EvaluateGlobalTransform() * geometry, unit_scale);
                rest      = compose_transform(make_float3(pose.scale.x, pose.scale.y, pose.scale.z), make_float3(pose.position.x, pose.position.y, pose.position.z), pose.rotation);
            }
            if (auto* mesh = item->GetMesh()) {
                GeometryMesh result;
                result.name = item->GetName();
                mesh_nodes.push_back(item);
                result.rest = rest;
                result.vertices.reserve(static_cast<std::size_t>(mesh->GetPolygonCount()) * 3);
                if (!mesh->GetElementNormal()) mesh->GenerateNormals();
                auto* normals = mesh->GetElementNormal();
                auto* colors  = mesh->GetElementVertexColor();
                for (int face = 0; face < mesh->GetPolygonCount(); ++face)
                    for (int corner = 0; corner < 3; ++corner) {
                        int control_point = mesh->GetPolygonVertex(face, corner);
                        auto position     = mesh->GetControlPointAt(control_point);
                        int normal_index  = normals->GetMappingMode() == fbxsdk::FbxGeometryElement::eByControlPoint ? control_point : face * 3 + corner;
                        if (normals->GetReferenceMode() == fbxsdk::FbxGeometryElement::eIndexToDirect) normal_index = normals->GetIndexArray().GetAt(normal_index);
                        auto normal = normals->GetDirectArray().GetAt(normal_index);
                        pyro::MeshVertex vertex{};
                        vertex.position     = make_float4(static_cast<float>(position[0]), static_cast<float>(position[1]), static_cast<float>(position[2]), 1);
                        vertex.normal       = make_float4(static_cast<float>(normal[0]), static_cast<float>(normal[1]), static_cast<float>(normal[2]), 0);
                        float normal_length = std::sqrt((vertex.normal.x * vertex.normal.x + vertex.normal.y * vertex.normal.y) + vertex.normal.z * vertex.normal.z);
                        vertex.normal.x /= normal_length;
                        vertex.normal.y /= normal_length;
                        vertex.normal.z /= normal_length;
                        if (colors) {
                            int index = colors->GetMappingMode() == fbxsdk::FbxGeometryElement::eByControlPoint ? control_point : face * 3 + corner;
                            if (colors->GetReferenceMode() == fbxsdk::FbxGeometryElement::eIndexToDirect) index = colors->GetIndexArray().GetAt(index);
                            auto color   = colors->GetDirectArray().GetAt(index);
                            vertex.color = {static_cast<float>(color.mRed), static_cast<float>(color.mGreen), static_cast<float>(color.mBlue), static_cast<float>(color.mAlpha)};
                        }
                        result.vertices.push_back(vertex);
                    }
                meshes.push_back(std::move(result));
            }
            for (int child = 0; child < item->GetChildCount(); ++child) self(self, item->GetChild(child));
        };
        visit(visit, scene->GetRootNode());
        for (auto& mesh : std::views::reverse(meshes)) {
            auto* source = mesh_nodes[&mesh - meshes.data()]->GetMesh();
            std::vector<float4> weights(source->GetControlPointsCount());
            std::vector<uint4> indices(source->GetControlPointsCount());
            std::vector<std::vector<std::pair<unsigned int, float>>> influences(source->GetControlPointsCount());
            for (int skin_index = 0; skin_index < source->GetDeformerCount(fbxsdk::FbxDeformer::eSkin); ++skin_index) {
                auto* skin = static_cast<fbxsdk::FbxSkin*>(source->GetDeformer(skin_index, fbxsdk::FbxDeformer::eSkin));
                mesh.skinned |= skin->GetClusterCount() > 0;
                for (int cluster_index = 0; cluster_index < skin->GetClusterCount(); ++cluster_index) {
                    auto* cluster   = skin->GetCluster(cluster_index);
                    auto* link      = cluster->GetLink();
                    auto rest       = geometry_pose(link->EvaluateGlobalTransform(), unit_scale);
                    auto bone_index = static_cast<unsigned int>(bones.size());
                    bone_nodes.push_back(link);
                    bones.push_back({link->GetName(), {}, compose_transform(make_float3(rest.scale.x, rest.scale.y, rest.scale.z), make_float3(rest.position.x, rest.position.y, rest.position.z), rest.rotation)});
                    auto& bone = bones.back();
                    fbxsdk::FbxAMatrix link_matrix, mesh_matrix;
                    cluster->GetTransformLinkMatrix(link_matrix);
                    cluster->GetTransformMatrix(mesh_matrix);
                    auto inverse      = link_matrix.Inverse() * mesh_matrix;
                    auto pose         = geometry_pose(inverse);
                    bone.inverse_bind = compose_transform(make_float3(pose.scale.x, pose.scale.y, pose.scale.z), make_float3(pose.position.x, pose.position.y, pose.position.z), pose.rotation);
                    for (int point = 0; point < cluster->GetControlPointIndicesCount(); ++point) {
                        int index    = cluster->GetControlPointIndices()[point];
                        float weight = static_cast<float>(cluster->GetControlPointWeights()[point]);
                        if (weight != 0.f) influences[index].emplace_back(bone_index, weight);
                    }
                }
            }
            for (std::size_t point = 0; point < influences.size(); ++point) {
                auto& values = influences[point];
                std::ranges::sort(values, [](auto a, auto b) { return a.second != b.second ? a.second > b.second : a.first > b.first; });
                if (values.size() > 4) values.resize(4);
                std::ranges::sort(values, {}, &std::pair<unsigned int, float>::first);
                float sum = 0;
                for (auto value : values) sum += value.second;
                float reciprocal = 1.f / sum;
                for (std::size_t slot = 0; slot < values.size(); ++slot) {
                    reinterpret_cast<float*>(&weights[point])[slot]        = values[slot].second * reciprocal;
                    reinterpret_cast<unsigned int*>(&indices[point])[slot] = values[slot].first;
                }
            }
            for (int face = 0; face < source->GetPolygonCount(); ++face)
                for (int corner = 0; corner < 3; ++corner) {
                    auto& vertex        = mesh.vertices[face * 3 + corner];
                    int point           = source->GetPolygonVertex(face, corner);
                    vertex.bone_weights = weights[point];
                    vertex.bone_indices = indices[point];
                }
        }
        for (int stack_index = 0; stack_index < scene->GetSrcObjectCount<fbxsdk::FbxAnimStack>(); ++stack_index) {
            auto* stack = scene->GetSrcObject<fbxsdk::FbxAnimStack>(stack_index);
            scene->SetCurrentAnimationStack(stack);
            auto interval = stack->GetLocalTimeSpan();
            GeometryAnimation animation;
            animation.name        = stack->GetName();
            animation.frame_rate  = static_cast<float>(frame_rate);
            animation.duration    = static_cast<float>(interval.GetDuration().GetSecondDouble());
            animation.frame_count = static_cast<std::size_t>(animation.duration * animation.frame_rate) + 1;
            animation.meshes.resize(meshes.size());
            for (auto& track : animation.meshes) track.transforms.reserve(animation.frame_count);
            animation.bones.reserve(animation.frame_count * bones.size());
            animation.skinning.reserve(animation.frame_count * bones.size());
            float time = static_cast<float>(interval.GetStart().GetSecondDouble());
            for (std::size_t frame = 0; frame < animation.frame_count; ++frame) {
                fbxsdk::FbxTime sample;
                sample.SetSecondDouble(time);
                for (const auto& mesh : meshes) {
                    auto* mesh_node = mesh_nodes[&mesh - meshes.data()];
                    fbxsdk::FbxAMatrix geometry;
                    geometry.SetT(mesh_node->GetGeometricTranslation(fbxsdk::FbxNode::eSourcePivot));
                    geometry.SetR(mesh_node->GetGeometricRotation(fbxsdk::FbxNode::eSourcePivot));
                    geometry.SetS(mesh_node->GetGeometricScaling(fbxsdk::FbxNode::eSourcePivot));
                    auto matrix = mesh_node->EvaluateGlobalTransform(sample) * geometry;
                    animation.meshes[&mesh - meshes.data()].transforms.push_back(geometry_pose(matrix, unit_scale));
                }
                for (const auto& bone : bones) {
                    auto* bone_node = bone_nodes[&bone - bones.data()];
                    auto pose       = geometry_pose(bone_node->EvaluateGlobalTransform(sample), unit_scale);
                    auto matrix     = compose_transform(make_float3(pose.scale.x, pose.scale.y, pose.scale.z), make_float3(pose.position.x, pose.position.y, pose.position.z), pose.rotation);
                    animation.bones.push_back(matrix);
                    animation.skinning.push_back(multiply_transform(matrix, bone.inverse_bind));
                }
                time += 1.f / animation.frame_rate;
            }
            animations.push_back(std::move(animation));
        }
    }
    AnimationSample sample_animation(const GeometryAnimation& animation, const Node& item, std::span<const Value> values, double time) {
        auto read      = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
        float fps      = std::get<bool>(read("override_fps")) ? static_cast<float>(std::get<double>(read("fps"))) : animation.frame_rate;
        float duration = std::max(animation.duration, 0.f) + static_cast<float>(std::get<double>(read("duration_offset"))) / animation.frame_rate;
        float cursor   = static_cast<float>(time);
        if (fps != 0.f) {
            cursor -= static_cast<float>(std::get<double>(read("frame_offset"))) / std::abs(fps);
            duration *= std::abs(animation.frame_rate / fps);
        }
        float frames = std::abs(duration * fps) + 1.f;
        cursor *= fps;
        bool loop = std::get<bool>(read("loop_animation"));
        if (loop) {
            float remainder = std::abs(cursor) - std::round(std::abs(cursor) / std::abs(frames)) * std::abs(frames);
            if (remainder < 0.f) remainder += std::abs(frames);
            cursor = std::copysign(std::abs(remainder), cursor);
            if (cursor < 0.f) cursor += frames;
        } else if (fps >= 0.f) cursor = std::clamp(cursor, 0.f, frames);
        else cursor = std::clamp(cursor, -frames, 0.f) + frames;
        float frame = std::floor(cursor);
        int count = static_cast<int>(std::ceil(frames)), first = static_cast<int>(frame), second;
        if (loop) {
            first %= count;
            second = (first + 1) % count;
        } else {
            first  = std::clamp(first, 0, count - 1);
            second = std::min(first + 1, count - 1);
        }
        return {static_cast<std::size_t>(std::clamp(first, 0, static_cast<int>(animation.frame_count) - 1)), static_cast<std::size_t>(std::clamp(second, 0, static_cast<int>(animation.frame_count) - 1)), cursor - frame};
    }
    std::array<float, 16> sample_asset_transform(const GeometryAsset& asset, const Node& item, std::span<const Value> values, std::size_t control, double time) {
        auto read    = [&](std::string_view key) -> const Value& { return values[&parameter(item, key) - item.parameters.data()]; };
        int index    = std::get<int>(read("animation_index"));
        bool is_mesh = control < asset.meshes.size();
        if (asset.animations.empty() || index < 0 || !std::get<bool>(read("animated"))) return is_mesh ? asset.meshes[control].rest : asset.bones[control - asset.meshes.size()].rest;
        const auto& animation = asset.animations[index];
        auto frame            = sample_animation(animation, item, values, time);
        if (!is_mesh) {
            auto bone          = control - asset.meshes.size();
            const auto& first  = animation.bones[frame.first * asset.bones.size() + bone];
            const auto& second = animation.bones[frame.second * asset.bones.size() + bone];
            std::array<float, 16> result;
            for (int i = 0; i < 16; ++i) result[i] = second[i] * frame.weight + first[i] * (1.f - frame.weight);
            return result;
        }
        auto mesh_index   = control;
        const auto& track = animation.meshes[mesh_index].transforms;
        if (track.empty()) return asset.meshes[mesh_index].rest;
        const auto& first  = track[frame.first];
        const auto& second = track[frame.second];
        float weight = frame.weight, remaining = 1.f - weight;
        auto a = first.rotation, b = second.rotation;
        float cosine = ((a.w * b.w + a.x * b.x) + a.y * b.y) + a.z * b.z;
        if (cosine < -cosine) {
            b      = make_float4(-b.x, -b.y, -b.z, -b.w);
            cosine = -cosine;
        }
        float4 rotation;
        if (cosine <= .9999998807907104f) {
            float angle = static_cast<float>(arccosine(static_cast<double>(cosine)));
            float sine = std::sin(angle), left = std::sin(remaining * angle) / sine, right = std::sin(angle * weight) / sine;
            rotation = make_float4(b.x * right + a.x * left, b.y * right + a.y * left, b.z * right + a.z * left, b.w * right + a.w * left);
        } else rotation = make_float4(weight * (b.x - a.x) + a.x, weight * (b.y - a.y) + a.y, weight * (b.z - a.z) + a.z, weight * (b.w - a.w) + a.w);
        float length     = std::sqrt(((rotation.w * rotation.w + rotation.x * rotation.x) + rotation.y * rotation.y) + rotation.z * rotation.z);
        float reciprocal = 1.f / (length * length);
        float x = rotation.x * 0.f, y = rotation.y * 0.f, z = rotation.z * 0.f, w = rotation.w * 0.f;
        rotation      = make_float4(reciprocal * (((length * rotation.x - w) - z) - y), reciprocal * (((length * rotation.y - z) - w) + x), reciprocal * (((x + length * rotation.z) + y) - w), reciprocal * (((y + length * rotation.w) + x) + z));
        auto position = make_float3(second.position.x * weight + first.position.x * remaining, second.position.y * weight + first.position.y * remaining, second.position.z * weight + first.position.z * remaining);
        auto scale    = make_float3(second.scale.x * weight + first.scale.x * remaining, second.scale.y * weight + first.scale.y * remaining, second.scale.z * weight + first.scale.z * remaining);
        return compose_transform(scale, position, rotation);
    }
    void load_vector_field(Graph& graph, std::uint64_t id, const std::filesystem::path& path) {
        std::ifstream file;
        file.exceptions(std::ios::badbit | std::ios::failbit);
        file.open(path, std::ios::binary);
        std::string text(std::istreambuf_iterator<char>{file}, {});
        std::ranges::replace(text, ',', ' ');
        std::istringstream input(text);
        std::array<int, 3> size;
        input >> size[0] >> size[1] >> size[2];
        std::array<float, 6> bounds;
        for (auto& value : bounds) input >> value;
        auto count = static_cast<std::size_t>(size[0]) * size[1] * size[2];
        auto data  = std::make_shared<std::vector<std::byte>>(count * 4 * sizeof(float));
        for (std::size_t i = 0; i < count; ++i) {
            std::array<float, 4> value{};
            input >> value[0] >> value[1] >> value[2];
            std::memcpy(data->data() + i * sizeof(value), value.data(), sizeof(value));
        }
        auto& item      = graph.nodes[node_index(graph, id)];
        item.asset_path = path.string();
        item.data_size  = size;
        item.data       = std::move(data);
        touch(graph, Change::simulation);
    }
    void load_geometry(Graph& graph, std::uint64_t id, const std::filesystem::path& path) {
        auto asset   = std::make_shared<GeometryAsset>(path);
        auto& item   = graph.nodes[node_index(graph, id)];
        item.outputs = definition(item.kind).outputs;
        for (const auto& mesh : asset->meshes) item.outputs.push_back({mesh.name, Payload::control});
        for (const auto& bone : asset->bones) item.outputs.push_back({bone.name, Payload::control});
        item.geometry   = std::move(asset);
        item.asset_path = path.string();
        ++graph.topology_revision;
        touch(graph, Change::simulation);
    }
}
