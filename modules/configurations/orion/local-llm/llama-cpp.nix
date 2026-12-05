{
  config,
  lib,
  ...
}:
{
  configurations.nxllnix-orion = {
    nixos =
      {
        pkgs,
        config,
        ...
      }:
      {
        # == Hardware ==
        # AMD Radeon RX 7600 8GB VRAM
        # AMD Ryzen 9 9900x
        # 32GB 600MT/s DDR5
        # ASUS TUF Gaming B850M Plus II

        # Use integrated graphics for most programs. We need all the VRAM we can get
        # Also set BIOS -> Advanced -> NB Configuration -> Graphics type to IGPU
        environment.sessionVariables = {
          DRI_PRIME = 0;
          # AQ_DRM_DEVICES = "/dev/dri/card0";
        };

        environment.systemPackages = [
          config.services.llama-cpp.package
        ];

        systemd.services.llama-cpp = {
          serviceConfig = {
            LimitMEMLOCK = "infinity";
          };
        };

        services.llama-cpp = {
          enable = true;
          package = pkgs.llama-cpp.override {
            # blasSupport = true;
            # vulkanSupport = true;
            rocmSupport = true;
            rocmGpuTargets = [ "gfx1102" ];
          };
          openFirewall = true;
          settings = {
            host = "0.0.0.0";
            port = 4343;

            no-models-autoload = true;
            models-max = 1;
            # sleep-idle-seconds = 15 * 60;

            metrics = true;

            webui-config-file = "${./llama-web.config.json}";

            models-preset =
              let
                configure-model = pkgs.callPackage ./_configure-model.nix { };

                kv-quant = quant: {
                  cache-type-k = quant;
                  cache-type-v = quant;
                  cache-type-k-draft = quant;
                  cache-type-v-draft = quant;
                };

                qwen35moe = {
                  fit = "off";
                  n-gpu-layers = "all";
                  n-cpu-moe = 35;
                  # cpu-moe = true;
                  ubatch-size = 4096;
                  batch-size = 4096;

                  parallel = 2;
                  ctx-size = 100000;
                  kv-unified-per-slot = 100000;
                  kv-unified = true;

                  temperature = 0.6;
                  top-p = 0.95;
                  top-k = 20;
                } // kv-quant "q8_0";
              in
              (pkgs.formats.ini { }).generate "models-preset.ini" (
                lib.fix (self: {
                  "*" = {
                    verbosity = 4;

                    load-mode = "mmap+mlock";

                    threads = 6;

                    cache-ram = 512;

                    no-warmup = true;

                    reasoning-preserve = true;

                    no-mmproj-offload = true;

                    presence-penalty = 0.0;
                    repeat-penalty = 1.0;

                    # Disable EM and EN dash
                    grammar = "root ::= [^\\u2013\\u2014]*";
                  };

                  # https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF
                  "Dense/LFM3-1.7B" =
                    configure-model
                      {
                        repoId = "LiquidAI/LFM3-1.7B-GGUF";
                        rev = "bad5729bba61d076fff20d2548e62526665af215";
                        m = "LFM3-1.7B-QAD-Q4_0.gguf";
                        mHash = "43a7d09a0e9cba91b63eb7052488b9564569bddfd65754d2e426465e572a7452";
                      } {
                        # load-on-startup = true;

                        fit = "off";
                        n-gpu-layers = "all";
                        ubatch-size = 512;
                        batch-size = 512;

                        parallel = 2;
                        kv-unified-per-slot = 262144;
                        kv-unified = true;

                        temperature = 0.1;
                        top-k = 50;
                        repeat-penalty = 1.1;
                      }
                      // kv-quant "q8_0";

                  # https://huggingface.co/ornith-ai/Ornith-1.5-9B-GGUF
                  "Dense/Ornith-1.5-9B-MTP" =
                    configure-model
                      {
                        repoId = "ornith-ai/Ornith-1.5-9B-GGUF";
                        rev = "abdd624b12ebf020b767fff532ff44fe552b28c3";
                        m = "Ornith-1.5-9B-Q4_K_M.gguf";
                        mHash = "70c112196e0b7023803c9762752e46d29e612a92c83f995bc3ba1ceb07e8fab6";
                        mm = "mmproj-Ornith-1.5-9B-BF16.gguf";
                        mmHash = "626f9f90627402a6bf4a999111d0fbd69b5fcca7aa8ba089d69e5f10e8858e1d";
                        # MTP built in
                      }
                      {
                        load-on-startup = true;

                        fit = "off";
                        n-gpu-layers = "all";
                        ubatch-size = 512;
                        batch-size = 512;

                        parallel = 2;
                        ctx-size = 100000;
                        kv-unified-per-slot = 100000;
                        kv-unified = true;

                        # spec-type = "draft-mtp";
                        # spec-draft-n-max = 1;

                        temperature = 0.6;
                        top-p = 0.95;
                        top-k = 20;
                      }
                      // kv-quant "q8_0";
                  
                  # https://huggingface.co/peculiar-ragdoll/Cyber-Tiel-Coder-35B-A3B-GGUF
                  "MoE/Cyber-Tiel-Coder-35B-A3B" =
                    configure-model
                      {
                        # repoId = "peculiar-ragdoll/Cyber-Tiel-Coder-35B-A3B-GGUF-MTP";
                        # rev = "fa19d4f33561dc0d107c2a2f8943f1ca2e288109";
                        # m = "Cyber-Tiel-Coder-35B-A3B-MTP-UD-Q4_K_XL.gguf";
                        # mHash = "0bbcf3cc9be4c976bad20e641baf629dad9c178d39ebdc9cd72129179943c06a";
                        repoId = "peculiar-ragdoll/Cyber-Tiel-Coder-35B-A3B-GGUF";
                        rev = "644bee2e6b9a75aa64c3bb818aaeeebe43d862bb";
                        m = "Cyber-Tiel-Coder-35B-A3B-UD-Q4_K_M.gguf";
                        mHash = "fb4bc6c873afb6106b5eacc670a06fcd45052228c858de812d0426c8cea536dc";
                        mm = "mmproj-BF16.gguf";
                        mmHash = "d9ce31026d1cb1f3f8d5152e2e2a014d9d2b302b6c93a7dc07bb0a0487f52837";
                        mtp = "mtp-Cyber-Tiel-Coder-35B-A3B.gguf";
                        mtpHash = "34f22d95765353f538f035119d7a73fda72b3ac1a4dd083e234d5eb10e5ae341";
                      }
                      {
                        # load-on-startup = true;
                      }
                    // qwen35moe;

                  # https://huggingface.co/ornith-ai/Ornith-1.5-35B-A3B-GGUF
                  "MoE/Ornith-1.5-35B-A3B" =
                    configure-model
                      {
                        repoId = "ornith-ai/Ornith-1.5-35B-A3B-GGUF";
                        rev = "12393612fd4f730ff5aadc23e9b8f9648aa49ceb";
                        m = "Ornith-1.5-35B-Q4_K_M.gguf";
                        mHash = "42739874cc2ccfdb8523b23fbe52e29b2a7555c8176737ca9ca0b5d59859d41f";
                        mm = "mmproj-Ornith-1.5-35B-BF16.gguf";
                        mmHash = "1921a36a85aee56cd2abd27f46701802c9d85a33474792e600df6c3b282a135d";
                        # MTP built in
                      }
                      {
                        # load-on-startup = true;
                      }
                    // qwen35moe;

                  # https://huggingface.co/HauhauCS/Qwen3.6-35B-A3B-Uncensored-HauhauCS-Aggressive
                  "MoE/Qwen-3.6-35B-A3B-Uncensored" =
                    configure-model
                      {
                        repoId = "HauhauCS/Qwen3.6-35B-A3B-Uncensored-HauhauCS-Aggressive";
                        rev = "f12a584fecbeb5f20001130d8ecd66c9327ae685";
                        m = "Qwen3.6-35B-A3B-Uncensored-HauhauCS-Aggressive-Q4_K_P.gguf";
                        mHash = "8d344a4336d8ea7da0cbfc12792d1471e568be7abe8930c52260698bfd01d731";
                        mm = "mmproj-Qwen3.6-35B-A3B-Uncensored-HauhauCS-Aggressive-f16.gguf";
                        mmHash = "c8e702344a81f8c226a914aa980ed6e1f604bce9374f1fed8e65c896908af414";
                      }
                      {
                        # load-on-startup = true;
                      }
                    // qwen35moe;
                })
              );
          };
        };
      };

    home = { pkgs, ... }: {
      home.packages = with pkgs; [
        opencode
        jq
        python3
        nodejs
      ];

      persisted.directories = [
        ".config/opencode"
        ".local/share/opencode"
        ".cache/opencode"
      ];
    };
  };

  perSystem = { pkgs, ... }: {
    packages.llama-config =
      config.flake.nixosConfigurations.nxllnix-orion.config.services.llama-cpp.settings.models-preset;
  };
}
