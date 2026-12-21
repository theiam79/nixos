BWS_ACCESS_TOKEN=$(<"$CREDENTIALS_DIRECTORY/bws-token")
export BWS_ACCESS_TOKEN

secret() {
  bws secret get "$1" | jq -er .value
}

key_id=$(secret "$ACCESS_KEY_ID_SECRET")
secret_key=$(secret "$SECRET_ACCESS_KEY_SECRET")
password=$(secret "$PASSWORD_SECRET")

umask 077
out=$RUNTIME_DIRECTORY
printf 'AWS_ACCESS_KEY_ID=%s\nAWS_SECRET_ACCESS_KEY=%s\n' "$key_id" "$secret_key" >"$out/env.new"
printf '%s' "$password" >"$out/password.new"
mv "$out/env.new" "$out/env"
mv "$out/password.new" "$out/password"
