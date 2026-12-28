return {
  version = "1.11",
  luaversion = "5.1",
  tiledversion = "1.12.1",
  name = "church_objects",
  class = "",
  tilewidth = 320,
  tileheight = 800,
  spacing = 0,
  margin = 0,
  columns = 0,
  objectalignment = "unspecified",
  tilerendersize = "tile",
  fillmode = "stretch",
  tileoffset = {
    x = 0,
    y = 0
  },
  grid = {
    orientation = "orthogonal",
    width = 1,
    height = 1
  },
  properties = {},
  wangsets = {},
  tilecount = 12,
  tiles = {
    {
      id = 0,
      image = "../../../assets/sprites/world/maps/church/arches.png",
      width = 200,
      height = 289
    },
    {
      id = 1,
      image = "../../../assets/sprites/world/maps/church/buttress_connectable.png",
      width = 100,
      height = 620
    },
    {
      id = 2,
      image = "../../../assets/sprites/world/maps/church/buttress_repeatable.png",
      width = 100,
      height = 620
    },
    {
      id = 3,
      image = "../../../assets/sprites/world/maps/church/buttress_tileable.png",
      width = 200,
      height = 800
    },
    {
      id = 4,
      image = "../../../assets/sprites/world/maps/church/distant_tower.png",
      width = 320,
      height = 100
    },
    {
      id = 5,
      image = "../../../assets/sprites/world/maps/church/spire.png",
      width = 320,
      height = 800
    },
    {
      id = 6,
      image = "../../../assets/sprites/world/maps/church/churchb_door.png",
      width = 40,
      height = 60
    },
    {
      id = 7,
      image = "../../../assets/sprites/world/maps/church/piano.png",
      width = 45,
      height = 33
    },
    {
      id = 8,
      image = "../../../assets/sprites/world/events/churchcandle/lit_1.png",
      width = 13,
      height = 18,
      animation = {
        {
          tileid = 8,
          duration = 125
        },
        {
          tileid = 9,
          duration = 125
        },
        {
          tileid = 10,
          duration = 125
        },
        {
          tileid = 11,
          duration = 125
        }
      }
    },
    {
      id = 9,
      image = "../../../assets/sprites/world/events/churchcandle/lit_2.png",
      width = 13,
      height = 18
    },
    {
      id = 10,
      image = "../../../assets/sprites/world/events/churchcandle/lit_3.png",
      width = 13,
      height = 18
    },
    {
      id = 11,
      image = "../../../assets/sprites/world/events/churchcandle/lit_4.png",
      width = 13,
      height = 18
    }
  }
}
