#!/bin/bash

if [[ $# -eq 0 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

element=${1//\'/\'\'}
query="SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass::text, p.melting_point_celsius::text, p.boiling_point_celsius::text
FROM elements e
JOIN properties p USING (atomic_number)
JOIN types t USING (type_id)
WHERE e.atomic_number::text = '${element}'
   OR e.symbol = '${element}'
   OR e.name = '${element}';"

if ! result=$(psql --username=freecodecamp --dbname=periodic_table -X -t --no-align --field-separator='|' -v ON_ERROR_STOP=1 -c "$query"); then
  exit 1
fi

if [[ -z $result ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

IFS='|' read -r atomic_number name symbol type atomic_mass melting_point boiling_point <<< "$result"
printf "The element with atomic number %s is %s (%s). It's a %s, with a mass of %s amu. %s has a melting point of %s celsius and a boiling point of %s celsius.\n" \
  "$atomic_number" "$name" "$symbol" "$type" "$atomic_mass" "$name" "$melting_point" "$boiling_point"
