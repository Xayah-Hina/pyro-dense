/*
 * Last Review: TODO: REVIEW
 * Last Update: 2026-11-05
 */

#include "math.cuh"
#include "modulation.cuh"
#include <algorithm>
#include <bit>
#include <charconv>
#include <cmath>
#include <numbers>
#include <span>
#include <string>
namespace node {
    std::uint64_t RandomState::next() {
        auto previous = state;
        state         = (increment | 1ull) + previous * 0x5851f42d4c957f2dull;
        auto word     = (((previous >> 59) + 5ull) ^ previous) * 0xaef17502108ef2d9ull;
        return std::rotr(word, static_cast<int>(previous >> 59));
    }
    double RandomState::uniform() { return static_cast<double>(next() & 0x1fffffffffffffull) * 0x1p-53; }
    double RandomState::normal() {
        constexpr std::array<std::uint32_t, 128> normal_thresholds{
            1991057938u,
            0u,
            1611602771u,
            1826899878u,
            1918584482u,
            1969227037u,
            2001281515u,
            2023368125u,
            2039498179u,
            2051788381u,
            2061460127u,
            2069267110u,
            2075699398u,
            2081089314u,
            2085670119u,
            2089610331u,
            2093034710u,
            2096037586u,
            2098691595u,
            2101053571u,
            2103168620u,
            2105072996u,
            2106796166u,
            2108362327u,
            2109791536u,
            2111100552u,
            2112303493u,
            2113412330u,
            2114437283u,
            2115387130u,
            2116269447u,
            2117090813u,
            2117856962u,
            2118572919u,
            2119243101u,
            2119871411u,
            2120461303u,
            2121015852u,
            2121537798u,
            2122029592u,
            2122493434u,
            2122931299u,
            2123344971u,
            2123736059u,
            2124106020u,
            2124456175u,
            2124787725u,
            2125101763u,
            2125399283u,
            2125681194u,
            2125948325u,
            2126201433u,
            2126441213u,
            2126668298u,
            2126883268u,
            2127086657u,
            2127278949u,
            2127460589u,
            2127631985u,
            2127793506u,
            2127945490u,
            2128088244u,
            2128222044u,
            2128347141u,
            2128463758u,
            2128572095u,
            2128672327u,
            2128764606u,
            2128849065u,
            2128925811u,
            2128994934u,
            2129056501u,
            2129110560u,
            2129157136u,
            2129196237u,
            2129227847u,
            2129251929u,
            2129268426u,
            2129277255u,
            2129278312u,
            2129271467u,
            2129256561u,
            2129233410u,
            2129201800u,
            2129161480u,
            2129112170u,
            2129053545u,
            2128985244u,
            2128906855u,
            2128817916u,
            2128717911u,
            2128606255u,
            2128482298u,
            2128345305u,
            2128194452u,
            2128028813u,
            2127847342u,
            2127648860u,
            2127432031u,
            2127195339u,
            2126937058u,
            2126655214u,
            2126347546u,
            2126011445u,
            2125643893u,
            2125241376u,
            2124799783u,
            2124314271u,
            2123779094u,
            2123187386u,
            2122530867u,
            2121799464u,
            2120980787u,
            2120059418u,
            2119015917u,
            2117825402u,
            2116455471u,
            2114863093u,
            2112989789u,
            2110753906u,
            2108037662u,
            2104664315u,
            2100355223u,
            2094642347u,
            2086670106u,
            2074676188u,
            2054300022u,
            2010539237u,
        };
        constexpr std::array<float, 128> normal_widths{
            1.7290404663583558e-09f,
            1.2680928529462676e-10f,
            1.689751810696194e-10f,
            1.9862687883343e-10f,
            2.223243117382978e-10f,
            2.4244936613904144e-10f,
            2.601613091623989e-10f,
            2.761198769629658e-10f,
            2.9073962681813725e-10f,
            3.042996965518796e-10f,
            3.169979556627567e-10f,
            3.289802041894774e-10f,
            3.4035738116777736e-10f,
            3.5121602848242617e-10f,
            3.61625090983253e-10f,
            3.7164057942185025e-10f,
            3.813085680537398e-10f,
            3.906675816178762e-10f,
            3.997501218933053e-10f,
            4.0858399996679395e-10f,
            4.1719308563337165e-10f,
            4.255982233303257e-10f,
            4.3381759295968436e-10f,
            4.4186720948857783e-10f,
            4.497613115272969e-10f,
            4.57512583373898e-10f,
            4.6513240481438345e-10f,
            4.726310454117311e-10f,
            4.800177477726209e-10f,
            4.873009773476156e-10f,
            4.944885056978876e-10f,
            5.015873272284921e-10f,
            5.086040477664255e-10f,
            5.155446070048697e-10f,
            5.224146670812502e-10f,
            5.292193350214802e-10f,
            5.359634958068682e-10f,
            5.426517013518151e-10f,
            5.492881705038144e-10f,
            5.558769555769061e-10f,
            5.624218868405251e-10f,
            5.689264614971989e-10f,
            5.75394121238304e-10f,
            5.818281967329142e-10f,
            5.882316855831959e-10f,
            5.946076964136182e-10f,
            6.009590047817426e-10f,
            6.072883862451306e-10f,
            6.135985053390414e-10f,
            6.19892026598734e-10f,
            6.261713370037114e-10f,
            6.324390455780815e-10f,
            6.386973727678935e-10f,
            6.449488165749528e-10f,
            6.511955974453087e-10f,
            6.574400468473129e-10f,
            6.636843297158634e-10f,
            6.699307220081607e-10f,
            6.761814441702541e-10f,
            6.824387166481927e-10f,
            6.887046488657234e-10f,
            6.949815167800466e-10f,
            7.012714853260604e-10f,
            7.075767749498141e-10f,
            7.13899661608508e-10f,
            7.202424212593428e-10f,
            7.266072743483676e-10f,
            7.329966078550854e-10f,
            7.394128087589991e-10f,
            7.458582640396116e-10f,
            7.523354716987285e-10f,
            7.588469852493063e-10f,
            7.653954137154528e-10f,
            7.719834771435785e-10f,
            7.786139510912449e-10f,
            7.852897221383159e-10f,
            7.920137878869582e-10f,
            7.987892014504894e-10f,
            8.056192379868321e-10f,
            8.125072836762115e-10f,
            8.194568912323064e-10f,
            8.264716688799467e-10f,
            8.3355555791087e-10f,
            8.407127216614185e-10f,
            8.479473234679347e-10f,
            8.552640262671218e-10f,
            8.626675485068347e-10f,
            8.701631637464402e-10f,
            8.777562010564566e-10f,
            8.854524335966119e-10f,
            8.932581896381464e-10f,
            9.011799639857543e-10f,
            9.092249730890956e-10f,
            9.174008219758889e-10f,
            9.25715837318819e-10f,
            9.341788453909317e-10f,
            9.42799727177146e-10f,
            9.515889187738935e-10f,
            9.605578554783278e-10f,
            9.697193048552322e-10f,
            9.790869226478094e-10f,
            9.886760299337993e-10f,
            9.985036131254788e-10f,
            1.008588212947359e-09f,
            1.0189509236369076e-09f,
            1.0296150598776421e-09f,
            1.040606933955246e-09f,
            1.0519566329136865e-09f,
            1.0636980185552147e-09f,
            1.0758701707302976e-09f,
            1.0885182755160372e-09f,
            1.101694735439196e-09f,
            1.115461056855338e-09f,
            1.1298901814171813e-09f,
            1.1450695946990663e-09f,
            1.1611052119775422e-09f,
            1.178127595480305e-09f,
            1.1962995039027646e-09f,
            1.2158286599728285e-09f,
            1.2369856250415978e-09f,
            1.2601323318151003e-09f,
            1.2857697129220469e-09f,
            1.3146201904845611e-09f,
            1.3477839955200466e-09f,
            1.3870635751089821e-09f,
            1.43574030442295e-09f,
            1.5008658760251592e-09f,
            1.6030947680434338e-09f,
        };
        constexpr std::array<float, 128> normal_heights{
            1.0f,
            0.963599681854248f,
            0.9362826943397522f,
            0.9130436182022095f,
            0.8922816514968872f,
            0.8732430338859558f,
            0.8555005788803101f,
            0.8387836217880249f,
            0.8229072093963623f,
            0.8077383041381836f,
            0.7931770086288452f,
            0.7791460752487183f,
            0.7655841708183289f,
            0.7524415850639343f,
            0.7396772503852844f,
            0.7272568941116333f,
            0.7151514887809753f,
            0.7033361196517944f,
            0.6917891502380371f,
            0.6804918646812439f,
            0.6694276928901672f,
            0.6585819721221924f,
            0.6479418277740479f,
            0.6374954581260681f,
            0.6272324919700623f,
            0.6171433925628662f,
            0.6072195172309875f,
            0.5974531769752502f,
            0.5878370404243469f,
            0.5783646702766418f,
            0.5690299868583679f,
            0.5598273873329163f,
            0.550751805305481f,
            0.5417983531951904f,
            0.5329626798629761f,
            0.5242405533790588f,
            0.5156282186508179f,
            0.5071220397949219f,
            0.49871864914894104f,
            0.4904148280620575f,
            0.48220765590667725f,
            0.47409430146217346f,
            0.466072142124176f,
            0.45813870429992676f,
            0.45029163360595703f,
            0.44252872467041016f,
            0.4348478317260742f,
            0.42724698781967163f,
            0.41972434520721436f,
            0.41227802634239197f,
            0.40490642189979553f,
            0.39760786294937134f,
            0.3903807997703552f,
            0.3832238018512726f,
            0.3761354684829712f,
            0.3691144585609436f,
            0.36215949058532715f,
            0.3552693724632263f,
            0.3484429717063904f,
            0.3416791558265686f,
            0.33497685194015503f,
            0.32833510637283325f,
            0.3217529058456421f,
            0.3152293860912323f,
            0.30876362323760986f,
            0.3023548424243927f,
            0.2960021495819092f,
            0.2897048592567444f,
            0.28346219658851624f,
            0.2772735059261322f,
            0.271138072013855f,
            0.2650552988052368f,
            0.25902456045150757f,
            0.25304529070854187f,
            0.24711695313453674f,
            0.24123899638652802f,
            0.23541094362735748f,
            0.22963231801986694f,
            0.22390270233154297f,
            0.21822164952754974f,
            0.21258877217769623f,
            0.20700371265411377f,
            0.20146611332893372f,
            0.1959756463766098f,
            0.19053204357624054f,
            0.18513499200344086f,
            0.17978426814079285f,
            0.1744796335697174f,
            0.16922089457511902f,
            0.16400785744190216f,
            0.1588403731584549f,
            0.15371830761432648f,
            0.14864157140254974f,
            0.14361007511615753f,
            0.13862377405166626f,
            0.13368265330791473f,
            0.12878671288490295f,
            0.12393598258495331f,
            0.11913054436445236f,
            0.11437050998210907f,
            0.10965602099895477f,
            0.1049872562289238f,
            0.10036443918943405f,
            0.09578784555196762f,
            0.09125780314207077f,
            0.08677466958761215f,
            0.08233889937400818f,
            0.07795098423957825f,
            0.07361150532960892f,
            0.06932111829519272f,
            0.06508058309555054f,
            0.06089077144861221f,
            0.05675266310572624f,
            0.05266740173101425f,
            0.048636294901371f,
            0.044660862535238266f,
            0.040742866694927216f,
            0.03688438981771469f,
            0.03308788686990738f,
            0.029356317594647408f,
            0.025693291798233986f,
            0.02210330404341221f,
            0.018592102453112602f,
            0.015167297795414925f,
            0.011839478276669979f,
            0.0086244847625494f,
            0.005548994988203049f,
            0.0026696291752159595f,
        };
        for (;;) {
            auto bits        = static_cast<std::uint32_t>(next());
            auto signed_bits = std::bit_cast<std::int32_t>(bits);
            auto index       = bits & 127u;
            double value     = static_cast<double>(normal_widths[index]) * static_cast<double>(signed_bits);
            auto magnitude   = signed_bits < 0 ? 0u - bits : bits;
            if (magnitude < normal_thresholds[index]) return value;
            if (!index) {
                double x, y;
                do {
                    x = logarithm(uniform()) * -.29047645161474317;
                    y = logarithm(uniform());
                } while (-y - y < x * x);
                return signed_bits < 1 ? -3.442619855899 - x : x + 3.442619855899;
            }
            float u     = static_cast<float>(uniform());
            float lower = normal_heights[index], upper = normal_heights[index - 1];
            if (static_cast<float>(std::exp(value * -.5 * value)) > (upper - lower) * u + lower) return value;
        }
    }
    namespace {
        struct Expression {
            std::string text;
            const std::function<std::array<double, 3>(int)>& input;
            RandomState& random;
            double time;
            int component;
            std::size_t position{};
            bool failed{};
            void whitespace() {
                while (position < text.size() && static_cast<unsigned char>(text[position]) <= 32u) ++position;
            }
            double call(std::string_view name, std::span<const double> args) {
                static constexpr std::array<std::string_view, 46> names{"rand", "norm_rand", "normal", "gaussian", "pass", "abs", "sqrt", "cbrt", "sin", "cos", "tan", "asin", "acos", "atan", "sinh", "cosh", "tanh", "floor", "ceil", "round", "trunc", "ln", "log", "loge", "log2", "log10", "exp", "exp2", "exp10", "sign", "saturate", "step", "inversesqrt", "invsqrt", "isqrt", "min", "max", "pow", "atan2", "rand_range", "norm_rand_args", "clamp", "lerp", "mix", "min3", "max3"};
                auto found   = std::ranges::find(names, name);
                int kind     = static_cast<int>(found - names.begin()) + 1;
                int expected = kind <= 4 ? 0 : kind == 32 || (kind >= 36 && kind <= 41) ? 2 : kind >= 42 ? 3 : 1;
                if (found == names.end() || args.size() != static_cast<std::size_t>(expected)) {
                    failed = true;
                    return 0.0;
                }
                double a = args.empty() ? 0.0 : args[0], b = args.size() < 2 ? 0.0 : args[1], c = args.size() < 3 ? 0.0 : args[2];
                switch (kind) {
                case 1: return random.uniform();
                case 2:
                case 3:
                case 4: return random.normal();
                case 5: return a;
                case 6: return std::abs(a);
                case 7: return std::sqrt(a);
                case 8: return std::pow(a, 1.0 / 3.0);
                case 9: return std::sin(a);
                case 10: return std::cos(a);
                case 11: return std::sin(a) / std::cos(a);
                case 12: return arcsine(a);
                case 13: return arccosine(a);
                case 14: return arctangent(a, 1.0);
                case 15: return std::copysign(std::abs((std::exp(a) - std::exp(-a)) * .5), a);
                case 16: return (std::exp(a) + std::exp(-a)) * .5;
                case 17:
                    {
                        double x = std::abs(a);
                        if (x > 44.014845965556525) return a < 0.0 ? -1.0 : 1.0;
                        if (x >= .625) return std::copysign(-2.0 / (std::exp(x + x) + 1.0) + 1.0, a);
                        if (a == 0.0) return a;
                        double square = a * a;
                        return (((-.9643991794250523 * square - 99.28772310019185) * square - 1614.6876844170845) * a * square) / (((112.81167849163293 + square) * square + 2235.4883906010045) * square + 4844.063053251255) + a;
                    }
                case 18: return std::floor(a);
                case 19: return std::ceil(a);
                case 20: return std::round(a);
                case 21: return std::trunc(a);
                case 22:
                case 23:
                case 24: return logarithm(a);
                case 25: return logarithm(a) / .6931471805599453;
                case 26: return logarithm(a) / 2.302585092994046;
                case 27: return std::exp(a);
                case 28: return std::exp2(a);
                case 29: return std::pow(10.0, a);
                case 30: return static_cast<double>((a > 0.0) - (a < 0.0));
                case 31: return std::clamp(a, 0.0, 1.0);
                case 32: return b < a ? 0.0 : 1.0;
                case 33:
                case 34:
                case 35: return std::pow(a, -.5);
                case 36: return std::min(a, b);
                case 37: return std::max(a, b);
                case 38: return std::pow(a, b);
                case 39: return arctangent(a, b);
                case 40:
                    {
                        double value = (b - a) * random.uniform() + a;
                        if (b <= value) value = std::max(a, b * .9999999999999998);
                        return value;
                    }
                case 41: return random.normal() * b + a;
                case 42: return std::min(std::max(a, b), c);
                case 43:
                case 44: return a * c + (1.0 - c) * b;
                case 45: return std::min(std::min(a, b), c);
                case 46: return std::max(std::max(a, b), c);
                default: return 0.0;
                }
            }
            double primary() {
                whitespace();
                if (position == text.size()) {
                    failed = true;
                    return 0.0;
                }
                if (text[position] == '+' || text[position] == '-') {
                    char op      = text[position++];
                    double value = primary();
                    return op == '-' ? -value : value;
                }
                double value = 0.0;
                std::string_view name;
                if (text[position] == '(') {
                    ++position;
                    value = binary(1);
                    whitespace();
                    if (position == text.size() || text[position++] != ')') failed = true;
                } else if ((text[position] >= '0' && text[position] <= '9') || text[position] == '.') {
                    auto begin = text.data() + position, end = text.data() + text.size();
                    if (end - begin > 2 && begin[0] == '0' && (begin[1] == 'x' || begin[1] == 'X' || begin[1] == 'b' || begin[1] == 'B' || begin[1] == 'o' || begin[1] == 'O')) {
                        std::uint64_t integer{};
                        int base    = begin[1] == 'x' || begin[1] == 'X' ? 16 : begin[1] == 'b' || begin[1] == 'B' ? 2 : 8;
                        auto parsed = std::from_chars(begin + 2, end, integer, base);
                        position    = static_cast<std::size_t>(parsed.ptr - text.data());
                        failed |= parsed.ec != std::errc{};
                        value = static_cast<double>(integer);
                    } else {
                        auto parsed = std::from_chars(begin, end, value);
                        failed |= parsed.ec != std::errc{};
                        if (parsed.ptr == begin) ++position;
                        else position = static_cast<std::size_t>(parsed.ptr - text.data());
                    }
                } else {
                    auto first = position;
                    while (position < text.size()) {
                        unsigned char c = text[position];
                        if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '.' || c == '_' || c == '[' || c == ']' || c >= 128) ++position;
                        else break;
                    }
                    name = std::string_view(text).substr(first, position - first);
                    if (name.empty()) {
                        ++position;
                        failed = true;
                    }
                    int port = name.empty() ? -1 : (name.front() | 32) - 'a';
                    if (port >= 0 && port < 3 && (name.size() == 1 || (name.size() == 3 && name[1] == '.' && name[2] >= 'x' && name[2] <= 'z') || (name.size() == 4 && name[1] == '[' && name[2] >= '0' && name[2] <= '2' && name[3] == ']'))) {
                        int c = name.size() == 1 ? component : name[1] == '.' ? name[2] - 'x' : name[2] - '0';
                        value = input(port)[c];
                        name  = {};
                    } else if (name == "t" || name == "T") {
                        value = time;
                        name  = {};
                    } else if (name == "pi" || name == "Pi" || name == "PI" || name == "π") {
                        value = std::numbers::pi;
                        name  = {};
                    } else if (name == "tau" || name == "Tau" || name == "TAU" || name == "τ") {
                        value = 2.0 * std::numbers::pi;
                        name  = {};
                    } else if (name == "phi" || name == "Phi" || name == "PHI" || name == "φ" || name == "ϕ") {
                        value = std::numbers::phi;
                        name  = {};
                    } else if (name == "e" || name == "E") {
                        value = std::numbers::e;
                        name  = {};
                    }
                }
                whitespace();
                bool called = false;
                while (position < text.size() && text[position] == '(') {
                    ++position;
                    std::array<double, 8> args{};
                    std::size_t count{};
                    whitespace();
                    if (position < text.size() && text[position] != ')')
                        for (;;) {
                            if (count == args.size()) {
                                failed = true;
                                return 0.0;
                            }
                            args[count++] = binary(1);
                            whitespace();
                            if (position == text.size() || text[position] != ',') break;
                            ++position;
                        }
                    if (position == text.size() || text[position++] != ')') failed = true;
                    if (!name.empty()) value = call(name, std::span(args).first(count));
                    else if (count == 1) value *= args[0];
                    else failed = true;
                    name   = {};
                    called = true;
                    whitespace();
                }
                if (!called && !name.empty()) failed = true;
                return value;
            }
            double binary(int minimum) {
                double value = primary();
                for (;;) {
                    whitespace();
                    if (position == text.size()) return value;
                    char op           = text[position];
                    int precedence    = op == '+' || op == '-' ? 1 : op == '*' || op == '/' || op == '%' ? 2 : op == '^' ? 3 : 0;
                    std::size_t width = 1;
                    if (op == '*' && position + 1 < text.size() && text[position + 1] == '*') {
                        precedence = 3;
                        width      = 2;
                        op         = '^';
                    }
                    if (precedence < minimum) return value;
                    position += width;
                    double right = binary(precedence + 1);
                    switch (op) {
                    case '+': value += right; break;
                    case '-': value -= right; break;
                    case '*': value *= right; break;
                    case '/':
                        failed |= right == 0.0;
                        value /= right;
                        break;
                    case '%':
                        {
                            failed |= right == 0.0;
                            double magnitude = std::abs(value), divisor = std::abs(right);
                            double remainder = magnitude - std::round(magnitude / divisor) * divisor;
                            if (remainder < 0.0) remainder += divisor;
                            value = std::copysign(remainder, value);
                            break;
                        }
                    case '^': value = std::pow(value, right); break;
                    }
                }
            }
        };
    }
    double evaluate_expression(std::string_view expression, const std::function<std::array<double, 3>(int)>& input, int component, double time, RandomState& random) {
        Expression parser{std::string(expression), input, random, time, component};
        char previous{};
        bool function = false;
        for (char c : expression) {
            if (c == '(' && ((previous >= 'a' && previous <= 'z') || (previous >= 'A' && previous <= 'Z'))) function = true;
            if (c != ' ') previous = c;
        }
        if (!function) std::ranges::replace(parser.text, ',', '.');
        double result = parser.binary(1);
        return parser.failed || !std::isfinite(result) || result == 0.0 ? 0.0 : result;
    }
    double remap_parameter(double value, std::array<double, 2> bounds, double exponent) {
        value = std::clamp(value, 0.0, 1.0);
        if (exponent == 0.0) exponent = 1.0;
        if (bounds[0] >= 0.0) {
            double fraction = std::pow(value, exponent);
            return bounds[0] * (1.0 - fraction) + bounds[1] * fraction;
        }
        double zero = -bounds[0] / (bounds[1] - bounds[0]);
        if (value < zero) return bounds[0] * std::pow(1.0 - value / zero, exponent);
        if (value == zero) return 0.0;
        return bounds[1] * std::pow((value - zero) / (1.0 - zero), exponent);
    }
}
