{
  flake.aspects.network._.sing-box.nixos =
    {
      pkgs,
      lib,
      ...
    }:

    let
      baseConfig = pkgs.writeText "sing-box-base.json" (
        lib.generators.toJSON { } {
          log = {
            level = "warn";
            timestamp = true;
          };

          dns = {
            servers = [
              {
                type = "local";
                tag = "dns-direct";
              }
              {
                type = "https";
                tag = "dns-remote";
                server = "dns.google";
                domain_resolver = "dns-direct";
                detour = "proxy";
              }
            ];

            rules = [
              {
                clash_mode = "direct";
                action = "route";
                server = "dns-direct";
              }
              {
                clash_mode = "global";
                action = "route";
                server = "dns-remote";
              }
              {
                rule_set = "geosite-cn";
                action = "route";
                server = "dns-direct";
              }
            ];

            final = "dns-remote";
            strategy = "ipv4_only";
          };

          inbounds = [
            {
              type = "tun";
              tag = "tun-in";
              address = [
                "172.19.0.1/30"
                "fdfe:dcba:9876::1/126"
              ];
              auto_route = true;
              auto_redirect = true;
              strict_route = true;
            }
          ];

          outbounds = [
            {
              type = "selector";
              tag = "proxy";
              outbounds = [
                "select"
                "direct"
              ];
              default = "select";
            }
          ];

          route = {
            rules = [
              { action = "sniff"; }
              {
                protocol = "dns";
                action = "hijack-dns";
              }
              {
                clash_mode = "direct";
                action = "route";
                outbound = "direct";
              }
              {
                clash_mode = "global";
                action = "route";
                outbound = "proxy";
              }
              {
                ip_is_private = true;
                action = "route";
                outbound = "direct";
              }
              {
                rule_set = "geosite-cn";
                action = "route";
                outbound = "direct";
              }
              {
                rule_set = "geoip-cn";
                action = "route";
                outbound = "direct";
              }
            ];

            rule_set = [
              {
                type = "local";
                tag = "geoip-cn";
                format = "binary";
                path = "${pkgs.sing-geoip}/share/sing-box/rule-set/geoip-cn.srs";
              }
              {
                type = "local";
                tag = "geosite-cn";
                format = "binary";
                path = "${pkgs.sing-geosite}/share/sing-box/rule-set/geosite-geolocation-cn.srs";
              }
            ];

            final = "proxy";
            auto_detect_interface = true;
            default_domain_resolver = "dns-direct";
          };

          services = [
            {
              type = "api";
              tag = "api";
              listen = "127.0.0.1";
              listen_port = 9090;

              dashboard = {
                enabled = true;
                path = "${pkgs.sing-box-dashboard}";
              };
            }
          ];

          experimental = {
            cache_file = {
              enabled = true;
              path = "/var/lib/sing-box/cache.db";
              store_dns = true;
            };
          };
        }
      );

      preStart = pkgs.writeShellScript "sing-box-pre-start" ''
        set -euo pipefail
        ${pkgs.jq}/bin/jq -n \
          --slurpfile base ${baseConfig} \
          --slurpfile sub "$CREDENTIALS_DIRECTORY/sub" '
            [ $sub[0].outbounds[]
              | select(.type as $t
                  | ["shadowsocks", "vmess", "vless", "trojan", "hysteria",
                     "hysteria2", "tuic", "shadowtls", "anytls", "naive"]
                  | index($t) != null)
              | select(.tag)
            ] as $nodes
            | $base[0]
            | .dns.rules = [
                {
                  domain: [ $nodes[].server | select(type == "string") ],
                  action: "route",
                  server: "dns-direct"
                }
              ] + .dns.rules
            | .outbounds += [
                {
                  type: "selector",
                  tag: "select",
                  outbounds: ($nodes | map(.tag) | if length == 0 then ["direct"] else . end),
                  default: ($nodes[0].tag // "direct")
                },
                { type: "direct", tag: "direct" }
              ] + $nodes
          ' > "$CONFIGURATION_DIRECTORY/config.json.tmp"
        mv "$CONFIGURATION_DIRECTORY/config.json.tmp" "$CONFIGURATION_DIRECTORY/config.json"
      '';
    in
    {
      services.sing-box.enable = true;

      systemd.services.sing-box = {
        serviceConfig = {
          LoadCredential = "sub:/persist/home/shadowrz/Documents/sing-box/config.json";
          ExecStartPre = [ "${preStart}" ];
        };
      };

      hanekokoro.nixos.preservation.directories = [ "/var/lib/sing-box/" ];
    };
}
