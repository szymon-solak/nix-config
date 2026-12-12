{pkgs, ...}: {
  home.packages = [
    pkgs.quickshell
    pkgs.noctalia
  ];

  systemd.user.services.noctalia = {
    Unit = {
      Description = "Noctalia Shell Service";
      Requisite = ["graphical-session-pre.target"];
      After = ["graphical-session-pre.target"];
      PartOf = [
        "graphical-session.target"
      ];
    };

    Install = {
      WantedBy = ["graphical-session.target"];
    };

    Service = {
      ExecStart = "${pkgs.noctalia}/bin/noctalia";
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
