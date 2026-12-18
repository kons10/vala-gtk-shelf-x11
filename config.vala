using Json;
using GLib;

namespace Config {
    public const string APP_ID = "dock.ams.f5.si";
    public static int DOCK_HEIGHT = 60;
    public static double RADIUS_RATIO = 0.5;
    public static double WIDTH_RATIO = 1.0;
    public static double CONTROL_RATIO = 0.8;

    public static string LAUNCHER_CMD = "rofi -show drun";
    public static bool ANIMATION_ENABLED = true;
    public static int ANIMATION_DURATION = 800;
    public static string ANIMATION_EASING = "ease_out_back";

    private static bool loaded = false;

    public static void load_config(bool force = false) {
        if (loaded && !force) return;
        loaded = true;

        LAUNCHER_CMD = "rofi -show drun";
        ANIMATION_EASING = "ease_out_back";

        string config_dir = Path.build_filename(Environment.get_user_config_dir(), "gtk-shelf-x11");
        string config_file = Path.build_filename(config_dir, "config.json");

        if (!FileUtils.test(config_file, FileTest.EXISTS)) {
            DirUtils.create_with_parents(config_dir, 0755);
            save_default_config(config_file);
            return;
        }

        try {
            var parser = new Json.Parser();
            parser.load_from_file(config_file);
            var root_node = parser.get_root();
            if (root_node == null || root_node.get_node_type() != Json.NodeType.OBJECT) {
                warning("config.json の形式が不正なので既定値を使います: %s", config_file);
                return;
            }

            var root = root_node.get_object();

            if (root.has_member("DOCK_HEIGHT")) {
                var n = root.get_member("DOCK_HEIGHT");
                if (n.get_value_type() == typeof(int64)) DOCK_HEIGHT = (int)n.get_int();
            }
            if (root.has_member("RADIUS_RATIO")) {
                var n = root.get_member("RADIUS_RATIO");
                if (n.get_value_type() == typeof(double) || n.get_value_type() == typeof(int64)) {
                    RADIUS_RATIO = n.get_double();
                }
            }
            if (root.has_member("WIDTH_RATIO")) {
                var n = root.get_member("WIDTH_RATIO");
                if (n.get_value_type() == typeof(double) || n.get_value_type() == typeof(int64)) {
                    WIDTH_RATIO = n.get_double();
                }
            }
            if (root.has_member("CONTROL_RATIO")) {
                var n = root.get_member("CONTROL_RATIO");
                if (n.get_value_type() == typeof(double) || n.get_value_type() == typeof(int64)) {
                    CONTROL_RATIO = n.get_double();
                }
            }
            if (root.has_member("LAUNCHER_CMD")) {
                var n = root.get_member("LAUNCHER_CMD");
                if (n.get_value_type() == typeof(string)) LAUNCHER_CMD = n.get_string();
            }
            if (root.has_member("ANIMATION_ENABLED")) {
                var n = root.get_member("ANIMATION_ENABLED");
                if (n.get_value_type() == typeof(bool)) ANIMATION_ENABLED = n.get_boolean();
            }
            if (root.has_member("ANIMATION_DURATION")) {
                var n = root.get_member("ANIMATION_DURATION");
                if (n.get_value_type() == typeof(int64)) ANIMATION_DURATION = (int)n.get_int();
            }
            if (root.has_member("ANIMATION_EASING")) {
                var n = root.get_member("ANIMATION_EASING");
                if (n.get_value_type() == typeof(string)) ANIMATION_EASING = n.get_string();
            }
        } catch (Error e) {
            warning("設定ファイルの読み込みに失敗しました: %s", e.message);
        }
    }

    private static void save_default_config(string config_file) {
        var builder = new Json.Builder();
        builder.begin_object();
        builder.set_member_name("DOCK_HEIGHT");
        builder.add_int_value(DOCK_HEIGHT);
        builder.set_member_name("RADIUS_RATIO");
        builder.add_double_value(RADIUS_RATIO);
        builder.set_member_name("WIDTH_RATIO");
        builder.add_double_value(WIDTH_RATIO);
        builder.set_member_name("CONTROL_RATIO");
        builder.add_double_value(CONTROL_RATIO);
        builder.set_member_name("LAUNCHER_CMD");
        builder.add_string_value(LAUNCHER_CMD);
        builder.set_member_name("ANIMATION_ENABLED");
        builder.add_boolean_value(ANIMATION_ENABLED);
        builder.set_member_name("ANIMATION_DURATION");
        builder.add_int_value(ANIMATION_DURATION);
        builder.set_member_name("ANIMATION_EASING");
        builder.add_string_value(ANIMATION_EASING);
        builder.end_object();

        var gen = new Json.Generator();
        gen.pretty = true;
        gen.set_root(builder.get_root());

        try {
            gen.to_file(config_file);
        } catch (Error e) {
            warning("既定の設定ファイルの書き出しに失敗しました: %s", e.message);
        }
    }
}
