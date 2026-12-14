#include "gto_core.h"
#include <cctype>
#include <cmath>

namespace gto {

Pattern::At Pattern::at(double t) const {
    double all = 0;
    for (double v : ms) all += v;
    if (all <= 0) return {false, true, 0};
    const double round = std::floor(t / all);
    if (count && round >= count) return {false, true, 0};
    double left = t - round * all;
    for (std::size_t i = 0; i < ms.size(); ++i) {
        if (left < ms[i]) {
            // the last darkness is nothing to wait for
            if (i % 2 && i + 1 == ms.size() && count && round + 1 >= count) return {false, true, 0};
            return {i % 2 == 0, false, ms[i] - left};
        }
        left -= ms[i];
    }
    return {true, false, ms[0]}; // rounding: the next round
}

Result check(const Pattern& p, bool fast) {
    if (p.count < 0) return {InvalidArgument, "count is 0 (until torch_off) or how often"};
    if (p.ms.empty() || p.ms.size() > 4096) return {InvalidArgument, "a pattern has between 1 and 4096 times"};
    for (double v : p.ms)
        if (!(v >= kShortest && v <= kLongest)) return {InvalidArgument, "each time must be between 20 and 3600000 ms"};
    if (p.ms.size() % 2 && p.count != 1) return {InvalidArgument, "a pattern that repeats must end with an off time"};
    if (fast) return {};
    // when each flash starts, for one round and the three flashes after it: is the 4th within a second of the 1st?
    std::vector<double> starts;
    const std::size_t flashes = (p.ms.size() + 1) / 2;
    double t = 0;
    for (int round = 0; (!p.count || round < p.count) && starts.size() < flashes + 3; ++round)
        for (std::size_t i = 0; i < p.ms.size(); ++i) {
            if (i % 2 == 0) starts.push_back(t);
            t += p.ms[i];
        }
    for (std::size_t i = 3; i < starts.size(); ++i)
        if (starts[i] - starts[i - 3] < 990) // exactly three in a second are fine, also when rounded to whole ms
            return {TooFast, "more than three flashes in a second can cause seizures: torch_allow_fast_flashes(true) permits it"};
    return {};
}

Result morse(const std::string& text, double unit, Pattern& out) {
    static const struct { char c; const char* code; } table[] = {
        {'A', ".-"}, {'B', "-..."}, {'C', "-.-."}, {'D', "-.."}, {'E', "."}, {'F', "..-."}, {'G', "--."}, {'H', "...."}, {'I', ".."},
        {'J', ".---"}, {'K', "-.-"}, {'L', ".-.."}, {'M', "--"}, {'N', "-."}, {'O', "---"}, {'P', ".--."}, {'Q', "--.-"}, {'R', ".-."},
        {'S', "..."}, {'T', "-"}, {'U', "..-"}, {'V', "...-"}, {'W', ".--"}, {'X', "-..-"}, {'Y', "-.--"}, {'Z', "--.."},
        {'0', "-----"}, {'1', ".----"}, {'2', "..---"}, {'3', "...--"}, {'4', "....-"}, {'5', "....."}, {'6', "-...."}, {'7', "--..."},
        {'8', "---.."}, {'9', "----."}, {'.', ".-.-.-"}, {',', "--..--"}, {'?', "..--.."}, {'\'', ".----."}, {'!', "-.-.--"},
        {'/', "-..-."}, {'(', "-.--."}, {')', "-.--.-"}, {'&', ".-..."}, {':', "---..."}, {';', "-.-.-."}, {'=', "-...-"},
        {'+', ".-.-."}, {'-', "-....-"}, {'_', "..--.-"}, {'"', ".-..-."}, {'@', ".--.-."}};
    if (!(unit >= kShortest && unit <= 10000)) return {InvalidArgument, "unit_ms goes from 20 to 10000"};
    if (text.size() > 400) return {InvalidArgument, "at most 400 characters"};
    out.ms.clear();
    for (char raw : text) {
        if (raw == ' ' || raw == '\n' || raw == '\r' || raw == '\t') {
            if (!out.ms.empty()) out.ms.back() = 7 * unit; // between words
            continue;
        }
        const char c = static_cast<char>(std::toupper(static_cast<unsigned char>(raw)));
        const char* code = nullptr;
        for (const auto& e : table)
            if (e.c == c) code = e.code;
        if (!code) return {InvalidArgument, "there is no Morse code for a character of this text"};
        for (; *code; ++code) {
            out.ms.push_back(*code == '.' ? unit : 3 * unit);
            out.ms.push_back(unit);
        }
        out.ms.back() = 3 * unit; // between letters
    }
    if (out.ms.empty()) return {InvalidArgument, "the text is empty"};
    out.ms.back() = 7 * unit;
    return {};
}

} // namespace gto
