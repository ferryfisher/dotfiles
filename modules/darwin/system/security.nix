{
  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  networking.applicationFirewall = {
    enable = true;
    blockAllIncoming = true;
    enableStealthMode = true;
  };

  system.defaults = {
    CustomUserPreferences."com.apple.AdLib" = {
      allowApplePersonalizedAdvertising = false;
    };

    loginwindow = {
      DisableConsoleAccess = true;
      GuestEnabled = false;
    };

    screensaver = {
      askForPassword = true;
      askForPasswordDelay = 0;
    };
  };
}
