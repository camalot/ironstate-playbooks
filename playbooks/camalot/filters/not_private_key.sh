#!/usr/bin/env bash

set -euo pipefail

function test_not_private_key_string() {
  local value="$1"
  if [[ -z "$value" ]]; then
    return 1
  fi
  local first_lines
  IFS=$'\n' read -r -d '' -a first_lines <<< "$(echo "$value" | head -n 5)"
  local contains_private_key_indicators=0
  for line in "${first_lines[@]}"; do
    if [[ "$line" =~ PRIVATE\ KEY ]]; then
      contains_private_key_indicators=1
      break
    fi
  done
  local is_multi_line=$(( ${#first_lines[@]} > 1 ? 1 : 0 ))
  local is_private_key=$(( contains_private_key_indicators || is_multi_line ))
  [[ $is_private_key -eq 0 ]]
  # return true if the value is not a private key, false otherwise
  return $?
}


function test_not_private_key_file() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    return 1
  fi
  local first_lines
  IFS=$'\n' read -r -d '' -a first_lines <<< "$(head -n 5 "$file")"
  test_not_private_key_string "$(printf "%s\n" "${first_lines[@]}")"
  return $?
}

# $1 is the value to filter
# $2..$n are the arguments to the filter

value="$1"
if [[ -f "$value" ]]; then
  test_not_private_key_file "$value"
else
  test_not_private_key_string "$value"
fi
