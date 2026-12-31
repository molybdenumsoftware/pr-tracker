{
  perSystem =
    { pkgs, ... }:
    {
      _module.args.nodeToApiTest =
        name: node:
        pkgs.testers.nixosTest {
          inherit name;

          containers.pr-tracker-api = {
            system.stateVersion = "26.11";
            imports = [ node ];
          };

          testScript = ''
            pr_tracker_api.start()
            pr_tracker_api.wait_for_unit("pr-tracker-api.service")
            pr_tracker_api.wait_until_succeeds("journalctl -u pr-tracker-api.service | grep 'listening addr=socket://0.0.0.0:7000'")
            pr_tracker_api.succeed("curl --fail http://localhost:7000/api/v2/healthcheck")
            pr_tracker_api.succeed("journalctl -u pr-tracker-api.service | grep 'uri=/api/v2/healthcheck'")
          '';
        };
    };
}
