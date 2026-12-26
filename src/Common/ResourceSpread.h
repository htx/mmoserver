/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#ifndef ANH_COMMON_RESOURCESPREAD_H
#define ANH_COMMON_RESOURCESPREAD_H

#include <algorithm>

namespace common {

// How a resource lies on a planet: fields of it, strongest in their middle,
// and nothing between them. Its spawn takes a window of smooth noise for the
// planet; the noise is stretched from its lowest to its highest value there,
// what is below `bare` counts as none, and the highest is `peak`.
class ResourceSpread {
public:
    static constexpr float kPlanetSize = 16384.0f;      // metres, around 0, 0

    // x1 .. x2 and y1 .. y2: the window of the noise the planet covers.
    ResourceSpread(double x1, double x2, double y1, double y2, double peak, double bare)
        : x1_(x1), x2_(x2), y1_(y1), y2_(y2)
        , peak_(std::clamp(peak, 0.0, 1.0)), bare_(std::clamp(bare, 0.0, 0.99)) {}

    ResourceSpread() : ResourceSpread(0, 1, 0, 1, 0, 0) {}

    double noiseX(float x) const { return x1_ + (x2_ - x1_) * (x / kPlanetSize + 0.5); }
    double noiseY(float z) const { return y1_ + (y2_ - y1_) * (z / kPlanetSize + 0.5); }

    // Looks at the noise all over the planet, `steps` places each way.
    template<typename Noise>
    void measure(Noise noise, int steps) {
        lowest_ = 1e9;
        highest_ = -1e9;
        for (int row = 0; row <= steps; ++row) {
            for (int column = 0; column <= steps; ++column) {
                const double value = noise(noiseX((column / float(steps) - 0.5f) * kPlanetSize),
                                           noiseY((row / float(steps) - 0.5f) * kPlanetSize));
                lowest_ = std::min(lowest_, value);
                highest_ = std::max(highest_, value);
            }
        }
    }

    // How rich a place is compared to the planet's others, 0 to 1 and about a half in the middle, also
    // where the ground has none: animals live there too.
    float richness(double value) const {
        return highest_ <= lowest_ ? 0.5f : static_cast<float>(std::clamp((value - lowest_) / (highest_ - lowest_), 0.0, 1.0));
    }

    // The part of the ground that is the resource, 0 to 1, for the noise there.
    float concentration(double value) const {
        if (highest_ <= lowest_) {
            return 0.0f;
        }
        const double part = (value - lowest_) / (highest_ - lowest_);
        return static_cast<float>(peak_ * std::clamp((part - bare_) / (1.0 - bare_), 0.0, 1.0));
    }

private:
    double x1_, x2_, y1_, y2_;
    double peak_;
    double bare_;
    double lowest_ = 0;
    double highest_ = 0;
};

}  // namespace common

#endif  // ANH_COMMON_RESOURCESPREAD_H
