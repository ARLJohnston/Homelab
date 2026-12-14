{ ... }: {
  imports = map (file: ./services + "/${file}")
    (builtins.attrNames (builtins.readDir ./services));
}
