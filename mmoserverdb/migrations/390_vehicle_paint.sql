-- Vehicles can be painted (docs/VEHICLES.md, "Paint"): the colours of frame and trim and how many calls from the datapad they last. A table of its own:
-- sf_DefaultVehicleCreate fills all columns of `vehicles`.
--
-- Safe to run twice.
USE swganh;

CREATE TABLE IF NOT EXISTS vehicle_paint (
  vehicle_id BIGINT(20) NOT NULL PRIMARY KEY,
  frame_color SMALLINT NULL COMMENT 'number in the palette of its frame; NULL: as it comes',
  trim_color SMALLINT NULL COMMENT 'and of its trim',
  lasts SMALLINT NOT NULL COMMENT 'calls until the colours are gone',
  CONSTRAINT fk_vehicle_paint_vehicles FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci COMMENT='colours of painted vehicles';
