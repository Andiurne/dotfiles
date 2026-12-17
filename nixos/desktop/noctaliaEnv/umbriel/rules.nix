{programs.umbriel.settings = {
window_rule = [
   {
      match.app_id = "UmbrielSharePicker|xdg-desktop-portal|input-terminal";
      blur = true;
      default_floating = true;
      default_position = {x = 0; y = 0; anchor = "center";};
   }
   {
      match.app_id = "swayimg";
      blur = true;
   }
   {
      match.app_id = "^dev.noctalia.Noctalia";
      default_floating = true;
      default_floating_size_px = {width = 1080; height = 920;};
      blur = true;
   }
   {
       match.app_id = "equibop|youtube-music";
       blur = true;
       #blur_optimized = true;
       default_workspace = 1;
   }
   {
      match = {
         app_id = "steam";
         title = "notification";
      };
      default_position = {x = 0; y = 0; anchor = "bottom_right";};
      default_focused = false;
   }
   {
      match.app_id = "kitty";
      default_scrolling_extent = 1. / 3.;
      blur = true;
      #blur_optimized = true;
   }
];
layer_rule = [
   {
      match.namespace = "^noctalia-bar-[^\"]+$";
      blur = true;
      blur_ignore_alpha = 0.5;
      blur_popups = true;
      blur_optimized = true;
   }
   {
      match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
      blur = true;
      blur_ignore_alpha = 0.5;
      blur_popups = true;
      blur_optimized = false;
   }
];
};}
