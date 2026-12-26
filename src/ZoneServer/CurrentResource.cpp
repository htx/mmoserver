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
#include "CurrentResource.h"
#include "ResourceType.h"




#include "Utils/logger.h"

#include <algorithm>


//=============================================================================

CurrentResource::CurrentResource(bool writeResourceMaps, std::string zoneName) 
	: Resource()
	, mWriteResourceMaps(writeResourceMaps)
	, mZoneName(zoneName)
{
}

//=============================================================================

CurrentResource::~CurrentResource()
{
}

//=============================================================================

float CurrentResource::getDistribution(float x,float z) const
{
    return mSpread.concentration(_noiseAt(mSpread.noiseX(x),mSpread.noiseY(z)));
}

float CurrentResource::getRichness(float x,float z) const
{
    return mSpread.richness(_noiseAt(mSpread.noiseX(x),mSpread.noiseY(z)));
}

//=============================================================================

double CurrentResource::_noiseAt(double x,double y) const
{
    // Any height that isn't whole: on whole ones the noise is 0 at each point
    // of its grid.
    return mNoiseModule.GetValue(x,0.5,y);
}

//=============================================================================

void CurrentResource::buildDistributionMap()
{
    mNoiseModule.SetPersistence(std::clamp(mNoiseMapPersistence,0.0,1.0));
    mNoiseModule.SetOctaveCount(std::clamp<int>(mNoiseMapOctaves,1,6));
    mNoiseModule.SetFrequency(mNoiseMapFrequency > 0.0 ? mNoiseMapFrequency : 1.0);

    if(mNoiseMapBoundsX1 >= mNoiseMapBoundsX2 || mNoiseMapBoundsY1 >= mNoiseMapBoundsY2)
        LOG(WARNING) << "Resource " << mName.getAnsi() << " has no window of noise, it is nowhere to be found";

    mSpread = common::ResourceSpread(mNoiseMapBoundsX1,mNoiseMapBoundsX2,mNoiseMapBoundsY1,mNoiseMapBoundsY2,mNoiseMapScale,mNoiseMapBias);
    // a look every 128 m; the fields are kilometres across
    mSpread.measure([this] (double x,double y) { return _noiseAt(x,y); },128);

    if(mWriteResourceMaps)
    {
        BString fileName = (int8*)(mZoneName).c_str();
        fileName << "_" << mName.getAnsi() << ".bmp";

        LOG(INFO) << "Writing File " << fileName.getAnsi();

        const int size = 512;
        const float metres = common::ResourceSpread::kPlanetSize / size;
        noise::utils::NoiseMap map(size,size);
        for(int row = 0; row < size; ++row)
            for(int column = 0; column < size; ++column)
                map.SetValue(column,row,getDistribution((column - size / 2) * metres,(row - size / 2) * metres));

        noise::utils::RendererImage renderer;
        noise::utils::Image image;
        renderer.SetSourceNoiseMap(map);
        renderer.SetDestImage(image);

        renderer.ClearGradient();
        renderer.AddGradientPoint(0.0,noise::utils::Color(0,0,0,255));
        renderer.AddGradientPoint(0.5,noise::utils::Color(255,255,0,255));
        renderer.AddGradientPoint(1.0,noise::utils::Color(255,0,0,255));
        renderer.Render();

        noise::utils::WriterBMP writer;
        writer.SetSourceImage(image);
        writer.SetDestFilename(fileName.getAnsi());
        writer.WriteDestFile();
    }
}

//=============================================================================
