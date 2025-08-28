#!/bin/bash

# Variables
registry="$1"
repository="$2"
version="$3"

# Validate version argument
if [ -z "$version" ]; then
  echo "Error: Version argument is missing."
  exit 1
fi

# Fetch all tags and store them in an array
json=$(aws ecr describe-images --repository-name "$repository" --output json)
if [ -z "$json" ]; then
  echo "Error: Failed to retrieve image details for repository $repository."
  exit 1
fi

mapfile -t tags < <(echo "$json" | jq -r '.imageDetails[].imageTags[]')

# Compare the version with the tags array
match=false
for tag in "${tags[@]}"; do
  if [[ "$tag" == "$version" ]]; then
    match=true
    break
  fi
done

# Display the result
echo "Tags for $registry/$repository:"
if [ "$match" = true ]; then
  echo "Match found for version $version."
  exit 1
else
  echo "No match found for version $version."
  exit 0
fi
