{ pkgs, ... }:
{
  services.slimserver = {
    enable = true;
  };

  environment.systemPackages = [
    (pkgs.perl.withPackages (
      p: with p; [
        NetSSLeay
        CryptOpenSSLBignum
        CryptOpenSSLRSA
        IOSocketSSL
      ]
    ))
  ]
  ++ [
    pkgs.soloist
  ];

  systemd.services.slimserver.environment = {
    PERL5LIB = "${
      pkgs.perl.withPackages (
        p: with p; [
          NetSSLeay
          CryptOpenSSLBignum
          CryptOpenSSLRSA
          IOSocketSSL
        ]
      )
    }/${pkgs.perl.libPrefix}";
  };

  systemd.services.slimserver.serviceConfig = {
    RestrictAddressFamilies = [
      "AF_INET"
      "AF_INET6"
      "AF_UNIX"
      "AF_NETLINK"
    ];
  };

  networking.firewall.allowedTCPPorts = [
    9000
    9090
    3483
    4070
  ];
  networking.firewall.allowedTCPPortRanges = [
    {
      from = 30000;
      to = 65535;
    }
  ];
  networking.firewall.allowedUDPPorts = [
    3483
    4070
    5353 # mDNS
  ];
}
