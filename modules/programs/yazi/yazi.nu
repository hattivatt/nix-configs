def --env y [...args] {
  let tmp = (mktemp -t "yazi-cwd.XXXXX")
  ^yazi ...$args --cwd-file $tmp
  cd $env.HOME

  let cwd = (open $tmp)
  if $cwd != "" and $cwd != $env.PWD {
    cd $cwd
  }
  rm -fp $tmp
}
$env.config.keybindings = ($env.config.keybindings | append {
      name: yazi_cd
      modifier: control
      keycode: char_y
      mode: [emacs, vi_normal, vi_insert]
      event: {
          send: executehostcommand
          cmd: "y"
      }
})
