namespace Rheo.Tests;

public class EngineInfoTests
{
    [Fact]
    public void TheTestProjectLoadsTheEngineAssembly()
    {
        Assert.Equal(EngineInfo.Name, typeof(EngineInfo).Assembly.GetName().Name);
    }
}
