#!/bin/bash


####################################################################################################################
#               This script is to fetch the number of user are collaborator of a project
#
#
#
# Author: Saad Khan
# Created date: 10/12/2026
# github: saadkhanexe
# Approach for any collaborations or queries 
# ##################################################################################################################

# GitHub API URL
API_URL="https://api.github.com"

# GitHub username and personal access token
USERNAME=$username
TOKEN=$token

# User and Repository information
REPO_OWNER=$1
REPO_NAME=$2

# Function to make a GET request to the GitHub API
function github_api_get {
    local endpoint="$1"
    local url="${API_URL}/${endpoint}"

    # Send a GET request to the GitHub API with authentication
    curl -s -u "${USERNAME}:${TOKEN}" "$url"
}

# Function to list users with read access to the repository
function list_users_with_read_access {
    local endpoint="repos/${REPO_OWNER}/${REPO_NAME}/collaborators"

    # Fetch the list of collaborators on the repository
    collaborators="$(github_api_get "$endpoint" | jq -r '.[] | select(.permissions.pull == true) | .login')"

    # Display the list of collaborators with read access
    if [[ -z "$collaborators" ]]; then
        echo "No users with read access found for ${REPO_OWNER}/${REPO_NAME}."
    else
        echo "Users with read access to ${REPO_OWNER}/${REPO_NAME}:"
        echo "$collaborators"
    fi
}


# Function to check if user is executing the script properly
function helper() {
   expected_args=2
   if [ $# -ne $expected_args ]; then
	   echo "please execute the script with required arg"
   fi
}

# Function to display repository statistics
function repository_statistics {

    local endpoint="repos/${REPO_OWNER}/${REPO_NAME}"

    local repo_data="$(github_api_get "$endpoint")"
    local users_data="$(github_api_get "$endpoint/collaborators")"

    # Validate API response
    if ! echo "$users_data" | jq -e 'type == "array"' > /dev/null; then
        echo "Failed to fetch collaborator details."
        return 1
    fi

    # Count collaborators
    total=$(echo "$users_data" | jq 'length')

    read_count=$(echo "$users_data" | jq '[.[] | select(.permissions.pull == true)] | length')

    write_count=$(echo "$users_data" | jq '[.[] | select(.permissions.push == true)] | length')

    admin_count=$(echo "$users_data" | jq '[.[] | select(.permissions.admin == true)] | length')

    # Repository information
    visibility=$(echo "$repo_data" | jq -r '.visibility')
    stars=$(echo "$repo_data" | jq -r '.stargazers_count')
    forks=$(echo "$repo_data" | jq -r '.forks_count')

    # Display statistics
    echo ""
    echo "========================================"
    echo "        Repository Statistics"
    echo "========================================"
    echo "Repository          : $REPO_NAME"
    echo "Owner               : $REPO_OWNER"
    echo "Visibility          : $visibility"
    echo "Total Collaborators : $total"
    echo "Read Access         : $read_count"
    echo "Write Access        : $write_count"
    echo "Admin Access        : $admin_count"
    echo "Stars               : $stars"
    echo "Forks               : $forks"
    echo "========================================"
}


# Main script

helper "$@"

echo "Listing users with read access to ${REPO_OWNER}/${REPO_NAME}..."
list_users_with_read_access

repository_statistics

