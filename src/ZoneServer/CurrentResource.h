/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html

This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

#ifndef ANH_ZONESERVER_CURRENTRESOURCE_H
#define ANH_ZONESERVER_CURRENTRESOURCE_H

#include "Utils/typedefs.h"
#include "Resource.h"
#include "Common/ResourceSpread.h"
#include "ZoneServer/noiseutils.h"
#include <noise/noise.h>
#include <string>


//=============================================================================

class CurrentResource : public Resource
{
    friend class ResourceManager;

public:

    CurrentResource(bool writeResourceMaps, std::string zoneName);
    ~CurrentResource();

    void	buildDistributionMap();

    // The part of the ground at a place in the world that is this resource, 0 to 1.
    float	getDistribution(float x,float z) const;
    // How well fed the animals there are, 0 to 1 (ResourceSpread::richness).
    float	getRichness(float x,float z) const;

private:

    double	_noiseAt(double x,double y) const;

    // How it lies on the planet (common::ResourceSpread): the window of the
    // noise, its layers, the highest concentration (mNoiseMapScale) and the
    // part of the noise that counts as none (mNoiseMapBias).
    double	mNoiseMapBoundsX1,mNoiseMapBoundsX2;
    double	mNoiseMapBoundsY1,mNoiseMapBoundsY2;
    uint8	mNoiseMapOctaves;
    double	mNoiseMapFrequency;
    double	mNoiseMapPersistence;
    double	mNoiseMapScale;
    double	mNoiseMapBias;

    noise::module::Perlin	mNoiseModule;
    common::ResourceSpread	mSpread;
	bool					mWriteResourceMaps;
	std::string				mZoneName;
};

#endif

