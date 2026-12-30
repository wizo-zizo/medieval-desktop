# Versicle and response: ℣ when the last command went well, ℟ in red with its status when it did not.
_scriptorium_prompt() {
  local s=$?
  if (( s )); then PS1='\[\e[2m\]\w\[\e[0m\] \[\e[31m\]℟ '"$s"'\[\e[0m\] '; else PS1='\[\e[2m\]\w\[\e[0m\] \[\e[31m\]℣\[\e[0m\] '; fi
  return $s
}
case ";${PROMPT_COMMAND:-};" in *_scriptorium_prompt*) ;; *) PROMPT_COMMAND="_scriptorium_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}";; esac
