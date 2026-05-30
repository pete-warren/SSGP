#!/bin/bash

APP_CONFIG=~/.config/my_budget_app/secrets.env
APP_DATA=~/.local/share/my_budget_app
APP_STATE=~/.local/state/my_budget_app
source "$APP_CONFIG"



# On start, Refresh to get a new access code
ACCESS_TOKEN=$(curl https://oauth2.googleapis.com/token \
  -d client_id="$CLIENT_ID" \
  -d client_secret="$CLIENT_SECRET" \
  -d refresh_token="$REFRESH_TOKEN" \
  -d grant_type=refresh_token | jq -r '.access_token')

# before I get specific UID raw body info I need an array of the uids. 
UIDS=($(curl --url "imaps://imap.gmail.com/INBOX" --user "$EMAIL" --oauth2-bearer "$ACCESS_TOKEN" --request "UID SEARCH FROM \"$SENDER_1\""))

number_of_uids=0
for uid in "${UIDS[@]}"; do
	number_of_uids="$((number_of_uids +1))"
done

echo "Number of UIDs found: $number_of_uids"

# display number of UIDs found and list the new ones (ones not in the raw email dir.
current_uids=($(ls "$APP_DATA/raw/"))
number_of_uids_in_email_log=0
for uid in "${current_uids[@]}"; do
	number_of_uids_in_email_log="$((number_of_uids_in_email_log +1))"
done

echo "Number of UIDs in email log: $number_of_uids_in_email_log"
echo "New: $((number_of_uids - number_of_uids_in_email_log))"

new_uids_found_by_alg=0
len="${#current_uids[@]}"
for ((i = 0; i < len; i++)); do
	if [[ "${current_uids[$i]}"  ]]; then
		#echo "New UID found: $uid"
		new_uids_found_by_alg="$((new_uids_found_by_alg+1))"
 
	fi
done
echo "New UIDS found in alg: $new_uids_found_by_alg"	


# loop through array of UIDs and pull raw data into .local/shared/my_budget_app/raw
# Only needed on initalization for now. May adapt to loop (-l for loop) through new UIDs
if [[ $1 == '-l' ]]; then 
	for i in "${UIDS[@]}"; do
		curl --url "imaps://imap.gmail.com/INBOX" \
			--user "$EMAIL" \
			--oauth2-bearer "$ACCESS_TOKEN" \
			--request "UID FETCH $i BODY[]" > "$APP_DATA/raw/$i.eml"
	done
fi


