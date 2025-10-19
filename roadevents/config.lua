Config = {}

-- Performance settings
Config.RenderDistance = 150.0 
Config.UpdateInterval = 1000 
Config.SpawnInterval = 1200000 -- 20 minutes
Config.MaxActiveRoadworks = 5
Config.ClearTime = 90000 -- 1.5 minutes

-- Emergency service jobs
Config.EmergencyJobs = {
    'police',
    'sheriff',
    'ambulance',
    'fire'
}

-- Roadwork locations
Config.RoadworkLocations = {
    {x = 213.48, y = -808.44, z = 30.81, heading = 340.0, width = 15.0},
    {x = -48.37, y = -1098.66, z = 26.42, heading = 160.0, width = 12.0},
    {x = 294.14, y = -584.26, z = 43.26, heading = 252.0, width = 14.0},
    {x = 359.38, y = 282.17, z = 103.42, heading = 70.0, width = 13.0},
    {x = -11.78, y = -23.51, z = 69.52, heading = 160.0, width = 15.0},
    {x = 1701.21, y = 3752.78, z = 34.01, heading = 30.0, width = 12.0},
    {x = 1960.45, y = 3740.97, z = 32.34, heading = 120.0, width = 11.0},
    {x = -438.35, y = 6160.88, z = 31.48, heading = 315.0, width = 13.0},
    {x = -223.54, y = 6219.23, z = 31.49, heading = 45.0, width = 12.0},
    {x = 764.39, y = -1371.26, z = 26.27, heading = 180.0, width = 16.0},
    {x = -1527.34, y = -375.71, z = 41.25, heading = 50.0, width = 14.0},
    {x = 2534.84, y = 2592.04, z = 37.94, heading = 0.0, width = 15.0},
    {x = -2303.23, y = 267.87, z = 169.29, heading = 290.0, width = 13.0},
    {x = 834.19, y = -967.26, z = 26.34, heading = 0.0, width = 12.0},
    {x = -1055.74, y = -227.57, z = 37.84, heading = 205.0, width = 14.0},
    {x = 1145.43, y = -982.08, z = 45.41, heading = 280.0, width = 13.0},
    {x = -583.12, y = -927.85, z = 23.87, heading = 90.0, width = 12.0},
    {x = 1230.89, y = -1591.86, z = 53.77, heading = 200.0, width = 15.0},
    {x = -1821.55, y = 792.92, z = 138.09, heading = 135.0, width = 11.0},
    {x = 2679.73, y = 3514.82, z = 53.24, heading = 160.0, width = 13.0}
}

-- Props for roadworks
Config.RoadworkProps = {
    cones = {
        model = `prop_roadcone02a`,
        positions = { -- Relative positions
            {x = 0.0, y = 0.0, z = 0.0},
            {x = 2.5, y = 0.0, z = 0.0},
            {x = 5.0, y = 0.0, z = 0.0},
            {x = 7.5, y = 0.0, z = 0.0},
            {x = 10.0, y = 0.0, z = 0.0},
            {x = 0.0, y = -3.0, z = 0.0},
            {x = 2.5, y = -3.0, z = 0.0},
            {x = 5.0, y = -3.0, z = 0.0},
            {x = 7.5, y = -3.0, z = 0.0},
            {x = 10.0, y = -3.0, z = 0.0},
        }
    },
    machinery = {
        {model = `prop_compressor_03`, x = 5.0, y = -1.5, z = 0.0},
        {model = `prop_generator_01a`, x = 2.0, y = -1.5, z = 0.0}
    }
}