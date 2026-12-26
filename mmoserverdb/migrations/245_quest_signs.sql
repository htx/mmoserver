-- The sign over people with a quest (docs/QUESTS.md): the client shows it over those whose options have
-- the bit 0x800, for every player alike. An NPC has it with the attribute quest_sign, in the tables of
-- the NPCs or by a script. Here: the theater managers and the seven who have work in Jabba's palace.
-- Who else had it at the time isn't known; that people with quests did is ("Improved Interest indicator
-- ... over NPC heads", patch notes of 15 August 2003).
-- Safe to run twice; without it nobody has the sign.
USE swganh;

INSERT IGNORE INTO attributes (name, internal, attribute_internal_description) VALUES
  ('quest_sign', 1, 'An NPC has the client''s sign for people with a quest over the head');

INSERT IGNORE INTO persistent_npc_attributes (npc_id, attribute_id, value, `order`)
  SELECT talk.npc_id, sign.id, '1', 0
    FROM persistent_npc_attributes talk
   INNER JOIN attributes conversation ON (conversation.id = talk.attribute_id AND conversation.name = 'base_conversation')
   INNER JOIN attributes sign ON (sign.name = 'quest_sign')
   WHERE talk.value = '130' OR talk.value IN (SELECT CAST(g.conversation_id AS CHAR) FROM quest_givers g);
