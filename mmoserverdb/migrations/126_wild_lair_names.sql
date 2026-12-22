-- Wild lairs have plain names, by what they look like ("a pile of rocks", "a
-- mound of dirt"), as the swganh wiki's "Lairs" page has them; only a
-- mission's lair is named after its creature. The names are the client's
-- (lair_n), chosen by each lair model's appearance.
ALTER TABLE swganh.lair_templates
  ADD COLUMN IF NOT EXISTS wild_name char(255) NOT NULL DEFAULT '';

-- 26 lair models have no appearance in the Publish 14 client: a red box, as
-- the vesps' had (migration 072). They take a generic model that suits the
-- creature, and keep their name for the missions.
UPDATE swganh.lair_templates SET lair_object_string = 'object/tangible/lair/base/shared_nest_tree.iff'
 WHERE lair_object_string IN (
   'object/tangible/lair/peko_peko/shared_lair_peko_peko.iff',
   'object/tangible/lair/perlek/shared_lair_perlek.iff',
   'object/tangible/lair/pharple/shared_lair_pharple.iff',
   'object/tangible/lair/plumed_rasp/shared_lair_plumed_rasp.iff',
   'object/tangible/lair/skreeg/shared_lair_skreeg.iff',
   'object/tangible/lair/vynock/shared_lair_vynock.iff');
UPDATE swganh.lair_templates SET lair_object_string = 'object/tangible/lair/base/shared_poi_all_lair_insecthill_large.iff'
 WHERE lair_object_string IN (
   'object/tangible/lair/shear_mite/shared_lair_shear_mite.iff',
   'object/tangible/lair/tanc_mite/shared_lair_tanc_mite.iff');
UPDATE swganh.lair_templates SET lair_object_string = 'object/tangible/lair/base/shared_poi_all_lair_warren_small.iff'
 WHERE lair_object_string IN (
   'object/tangible/lair/squall/shared_lair_squall.iff',
   'object/tangible/lair/stintaril/shared_lair_stintaril.iff');
UPDATE swganh.lair_templates SET lair_object_string = 'object/tangible/lair/base/shared_poi_all_lair_warren_large.iff'
 WHERE lair_object_string IN (
   'object/tangible/lair/pugoriss/shared_lair_pugoriss.iff',
   'object/tangible/lair/quenker/shared_lair_quenker.iff');
UPDATE swganh.lair_templates SET lair_object_string = 'object/tangible/lair/base/shared_bramble_light.iff'
 WHERE lair_object_string IN (
   'object/tangible/lair/piket/shared_lair_piket.iff',
   'object/tangible/lair/shaupaut/shared_lair_shaupaut.iff',
   'object/tangible/lair/spined_snake/shared_lair_spined_snake.iff',
   'object/tangible/lair/swirl_prong/shared_lair_swirl_prong.iff',
   'object/tangible/lair/thune/shared_lair_thune.iff',
   'object/tangible/lair/verne/shared_lair_verne.iff');
UPDATE swganh.lair_templates SET lair_object_string = 'object/tangible/lair/base/shared_rancor_light.iff'
 WHERE lair_object_string IN (
   'object/tangible/lair/snorbal/shared_lair_snorbal.iff',
   'object/tangible/lair/torton/shared_lair_torton.iff');
UPDATE swganh.lair_templates SET lair_object_string = 'object/tangible/lair/base/shared_poi_all_lair_rock_shelter_large.iff'
 WHERE lair_object_string IN (
   'object/tangible/lair/purbole/shared_lair_purbole.iff',
   'object/tangible/lair/remmer/shared_lair_remmer.iff',
   'object/tangible/lair/roba/shared_lair_roba.iff',
   'object/tangible/lair/tusk_cat/shared_lair_tusk_cat.iff',
   'object/tangible/lair/veermok/shared_lair_veermok.iff',
   'object/tangible/lair/voritor_lizard/shared_lair_voritor_lizard.iff');

-- The models of a creature's own, by their appearance.
UPDATE swganh.lair_templates SET wild_name = 'generic_antpile'
 WHERE lair_object_string IN (
   'object/tangible/lair/angler/shared_lair_angler.iff',
   'object/tangible/lair/bark_mite/shared_lair_bark_mite.iff',
   'object/tangible/lair/capper_spineflap/shared_lair_capper_spineflap.iff',
   'object/tangible/lair/corellian_butterfly/shared_lair_corellian_butterfly.iff',
   'object/tangible/lair/dalyrake/shared_lair_dalyrake.iff',
   'object/tangible/lair/eopie/shared_lair_eopie_desert.iff',
   'object/tangible/lair/eopie/shared_lair_eopie_dune.iff',
   'object/tangible/lair/eopie/shared_lair_eopie.iff',
   'object/tangible/lair/eopie/shared_lair_eopie_mountain.iff',
   'object/tangible/lair/eopie/shared_lair_eopie_wasteland.iff',
   'object/tangible/lair/hermit_spider/shared_lair_hermit_spider.iff',
   'object/tangible/lair/horned_krevol/shared_lair_horned_krevol.iff',
   'object/tangible/lair/kwi/shared_lair_kwi.iff',
   'object/tangible/lair/merek/shared_lair_merek.iff',
   'object/tangible/lair/mynock/shared_lair_mynock.iff');
UPDATE swganh.lair_templates SET wild_name = 'generic_cave_small'
 WHERE lair_object_string IN (
   'object/tangible/lair/bageraset/shared_lair_bageraset.iff',
   'object/tangible/lair/blurrg/shared_lair_blurrg.iff',
   'object/tangible/lair/bolma/shared_lair_bolma.iff',
   'object/tangible/lair/brackaset/shared_lair_brackaset.iff',
   'object/tangible/lair/fambaa/shared_lair_fambaa.iff',
   'object/tangible/lair/gualama/shared_lair_gualama.iff',
   'object/tangible/lair/gurk/shared_lair_gurk.iff',
   'object/tangible/lair/hanadak/shared_lair_hanadak.iff',
   'object/tangible/lair/krayt_dragon/shared_lair_krayt_dragon.iff');
UPDATE swganh.lair_templates SET wild_name = 'rocks'
 WHERE lair_object_string IN (
   'object/tangible/lair/bantha/shared_lair_bantha_desert.iff',
   'object/tangible/lair/bantha/shared_lair_bantha_dune.iff',
   'object/tangible/lair/bantha/shared_lair_bantha.iff',
   'object/tangible/lair/bocatt/shared_lair_bocatt.iff',
   'object/tangible/lair/cu_pa/shared_lair_cu_pa_dune.iff',
   'object/tangible/lair/dewback/shared_lair_dewback_desert.iff',
   'object/tangible/lair/dewback/shared_lair_dewback.iff',
   'object/tangible/lair/graul/shared_lair_graul.iff',
   'object/tangible/lair/gronda/shared_lair_gronda.iff',
   'object/tangible/lair/huf_dun/shared_lair_huf_dun.iff',
   'object/tangible/lair/huurton/shared_lair_huurton.iff',
   'object/tangible/lair/kimogila/shared_lair_kimogila.iff',
   'object/tangible/lair/malkloc/shared_lair_malkloc.iff',
   'object/tangible/lair/rancor/shared_lair_rancor.iff',
   'object/tangible/lair/ronto/shared_lair_ronto.iff',
   'object/tangible/lair/base/shared_rancor_light.iff');
UPDATE swganh.lair_templates SET wild_name = 'generic_trash_pile'
 WHERE lair_object_string IN (
   'object/tangible/lair/bearded_jax/shared_lair_bearded_jax.iff',
   'object/tangible/lair/durni/shared_lair_durni.iff',
   'object/tangible/lair/kima/shared_lair_kima.iff',
   'object/tangible/lair/kliknik/shared_lair_kliknik.iff',
   'object/tangible/lair/mamien/shared_lair_mamien.iff',
   'object/tangible/lair/mott/shared_lair_mott.iff',
   'object/tangible/lair/worrt/shared_lair_worrt_desert.iff',
   'object/tangible/lair/worrt/shared_lair_worrt.iff');
UPDATE swganh.lair_templates SET wild_name = 'generic_bramble'
 WHERE lair_object_string IN (
   'object/tangible/lair/boar_wolf/shared_lair_boar_wolf.iff',
   'object/tangible/lair/bolle_bol/shared_lair_bolle_bol.iff',
   'object/tangible/lair/bol/shared_lair_bol.iff',
   'object/tangible/lair/bordok/shared_lair_bordok.iff',
   'object/tangible/lair/crystal_snake/shared_lair_crystal_snake.iff',
   'object/tangible/lair/falumpaset/shared_lair_falumpaset.iff',
   'object/tangible/lair/guf_drolg/shared_lair_guf_drolg.iff',
   'object/tangible/lair/gurnaset/shared_lair_gurnaset.iff',
   'object/tangible/lair/gurreck/shared_lair_gurreck.iff',
   'object/tangible/lair/kusak/shared_lair_kusak.iff',
   'object/tangible/lair/squill/shared_lair_squill_desert.iff',
   'object/tangible/lair/squill/shared_lair_squill.iff',
   'object/tangible/lair/base/shared_bramble_light.iff');
UPDATE swganh.lair_templates SET wild_name = 'generic_nest'
 WHERE lair_object_string IN (
   'object/tangible/lair/borgle/shared_lair_borgle.iff',
   'object/tangible/lair/carrion_spat/shared_lair_carrion_spat.iff',
   'object/tangible/lair/choku/shared_lair_choku.iff',
   'object/tangible/lair/chuba/shared_lair_chuba.iff',
   'object/tangible/lair/dune_lizard/shared_lair_dune_lizard.iff',
   'object/tangible/lair/dwarf_nuna/shared_lair_dwarf_nuna.iff',
   'object/tangible/lair/fanned_rawl/shared_lair_fanned_rawl.iff',
   'object/tangible/lair/flewt/shared_lair_flewt.iff',
   'object/tangible/lair/flite_rasp/shared_lair_flite_rasp.iff',
   'object/tangible/lair/flit/shared_lair_flit.iff',
   'object/tangible/lair/fynock/shared_lair_fynock.iff',
   'object/tangible/lair/gackle_bat/shared_lair_gackle_bat.iff',
   'object/tangible/lair/gubbur/shared_lair_gubbur.iff',
   'object/tangible/lair/gulginaw/shared_lair_gulginaw.iff',
   'object/tangible/lair/horned_rasp/shared_lair_horned_rasp.iff',
   'object/tangible/lair/krahbu/shared_lair_krahbu.iff',
   'object/tangible/lair/langlatch/shared_lair_langlatch.iff',
   'object/tangible/lair/mawgax/shared_lair_mawgax.iff',
   'object/tangible/lair/nuna/shared_lair_nuna.iff',
   'object/tangible/lair/base/shared_nest_tree.iff');
UPDATE swganh.lair_templates SET wild_name = 'generic_mound'
 WHERE lair_object_string IN (
   'object/tangible/lair/gnort/shared_lair_gnort.iff',
   'object/tangible/lair/ikopi/shared_lair_ikopi.iff',
   'object/tangible/lair/kaadu/shared_lair_kaadu.iff',
   'object/tangible/lair/murra/shared_lair_murra.iff',
   'object/tangible/lair/narglatch/shared_lair_narglatch.iff');
UPDATE swganh.lair_templates SET wild_name = 'bones'
 WHERE lair_object_string IN (
   'object/tangible/lair/womp_rat/shared_lair_womp_rat_desert.iff',
   'object/tangible/lair/womp_rat/shared_lair_womp_rat.iff',
   'object/tangible/lair/zucca_boar/shared_lair_zucca_boar_desert.iff');

-- The generic models.
UPDATE swganh.lair_templates SET wild_name = 'nest' WHERE lair_object_string LIKE 'object/tangible/lair/base/shared_poi_all_lair_nest_%';
UPDATE swganh.lair_templates SET wild_name = 'warren' WHERE lair_object_string LIKE 'object/tangible/lair/base/shared_poi_all_lair_warren_%';
UPDATE swganh.lair_templates SET wild_name = 'insecthill' WHERE lair_object_string LIKE 'object/tangible/lair/base/shared_poi_all_lair_insecthill_%';
UPDATE swganh.lair_templates SET wild_name = 'mound' WHERE lair_object_string LIKE 'object/tangible/lair/base/shared_poi_all_lair_mound_%';
UPDATE swganh.lair_templates SET wild_name = 'garbage' WHERE lair_object_string LIKE 'object/tangible/lair/base/shared_poi_all_lair_garbage_%';
UPDATE swganh.lair_templates SET wild_name = 'rock_shelter' WHERE lair_object_string LIKE 'object/tangible/lair/base/shared_poi_all_lair_rock_shelter_%';
