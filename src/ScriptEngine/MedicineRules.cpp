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

#include "MedicineRules.h"
#include "DotNetScripts.h"

#include <limits>
#include <vector>

Meal MedicineRules::eat(const std::map<std::string, std::string>& attributes, const std::string& species) const
{
    Meal meal;
    const DotNetMedicineApi* rules = mScripts ? mScripts->medicine() : nullptr;
    if (!rules)
    {
        return meal;
    }
    std::vector<DotNetTextPair> pairs;
    for (const auto& attribute : attributes)
    {
        pairs.push_back({attribute.first.c_str(), attribute.second.c_str()});
    }
    DotNetMeal data = {};
    const int32_t result = rules->eat(pairs.data(), static_cast<int32_t>(pairs.size()), species.c_str(), &data);
    meal.ok = result >= 0;
    meal.refused = data.refused;
    if (result <= 0)
    {
        return meal;
    }
    meal.food = data.food;
    meal.drink = data.drink;
    meal.family = data.family;
    meal.same = data.same == 0 ? common::SameBuff::Stacks : data.same == 1 ? common::SameBuff::StrongerWins : common::SameBuff::Refused;
    meal.inTheWay = data.inTheWay;
    meal.lasts = data.lasts;
    meal.uses = static_cast<uint32_t>(data.uses);
    meal.outlivesDeath = data.outlivesDeath != 0;
    for (int32_t i = 0; i < data.amountCount; ++i)
    {
        meal.amounts[data.names[i]] = data.amounts[i];
    }
    meal.icon = data.icon;
    meal.downer = data.downer;
    meal.downerLasts = data.downerLasts;
    meal.downerFalls = data.downerFalls;
    meal.downerIcon = data.downerIcon;
    meal.effect = static_cast<MealEffect>(data.effect);
    meal.amount = data.amount;
    meal.second = data.second;
    meal.says = data.says;
    meal.about = data.about;
    meal.ownWords = data.ownWords != 0;
    return meal;
}

double MedicineRules::most(const std::string& attribute) const
{
    const DotNetMedicineApi* rules = mScripts ? mScripts->medicine() : nullptr;
    return rules ? rules->most(attribute.c_str()) : std::numeric_limits<double>::infinity();
}

double MedicineRules::sickAgain(double whether, double when) const
{
    const DotNetMedicineApi* rules = mScripts ? mScripts->medicine() : nullptr;
    return rules ? rules->sickAgain(whether, when) : 0;
}
