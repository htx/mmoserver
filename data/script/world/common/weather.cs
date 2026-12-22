namespace Scripts.Common;

/// <summary>Random weather: mostly clear for ten minutes, sometimes something else for one.</summary>
[Script]
public sealed class WeatherController : Script
{
    protected override async Task Run()
    {
        TimeSpan until = TimeSpan.FromMinutes(10);
        while (true)
        {
            await Delay(until);
            bool clear = Random.Shared.Next(6) != 5;
            Weather weather = clear ? Weather.Clear : (Weather)Random.Shared.Next((int)Weather.Light, (int)Weather.Extreme + 1);
            until = TimeSpan.FromMinutes(clear ? 10 : 1);
            World.SetWeather(weather, Random.Shared.NextSingle(), Random.Shared.NextSingle(), Random.Shared.NextSingle());
        }
    }
}
