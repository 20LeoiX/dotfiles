if status is-interactive
    fastfetch
end

function fish_prompt
    set_color purple
    echo -n "󰣇"
    set_color purple
    echo -n " ~"
    set_color purple
    echo -n " ❯ "
    set_color normal
end
