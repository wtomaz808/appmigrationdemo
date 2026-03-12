using System.Web.Optimization;

namespace LegacyWebApp
{
    public class BundleConfig
    {
        public static void RegisterBundles(BundleCollection bundles)
        {
            // NOTE: Bundling disabled for legacy demo
            // For a workshop demo, we don't need script/style bundling
            // In a real modernization, you'd include jQuery, Bootstrap, etc.

            // Disable bundling optimizations for easier debugging
            BundleTable.EnableOptimizations = false;
        }
    }
}
