-- 33 weapons asked for a blaster power handler, a scope or a pistol barrel by names of the client's oldest templates (object/tangible/component/
-- shared_...), which nobody can make: what a weaponsmith makes is under component/weapon (KNOWN_ISSUES #215). The client only lets the kind of
-- thing into a slot that the slot asks for.
--
-- Safe to run twice; an older ZoneServer runs with it as before.
USE swganh;

UPDATE draft_slots SET resource_name = CONCAT('object/tangible/component/weapon/', SUBSTRING_INDEX(resource_name, '/', -1))
  WHERE resource_name IN ('object/tangible/component/shared_blaster_power_handler.iff', 'object/tangible/component/shared_scope_weapon.iff', 'object/tangible/component/shared_blaster_pistol_barrel.iff');
