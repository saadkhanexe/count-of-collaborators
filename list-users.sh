#!/bin/bash

# ==============================================================================
#                       GITHUB REPOSITORY AUDITOR
# ==============================================================================
#
# Description:
#   A Bash-based utility for analyzing GitHub repositories using the REST API.
#
# Features:
#   - Collaborator listing and permission analysis
#   - Repository statistics, visibility, stars and forks
#   - Repository activity and latest commit information
#
# Usage:
#   ./list-users.sh <repo_owner> <repo_name>
#
# Dependencies:
#   Bash | curl | jq | GitHub Personal Access Token
#
# Author       : Saad Ahmed Khan
# Created On   : 10 December 2026
# Version      : v0.3.0
# GitHub       : https://github.com/saadkhanexe
#
# Contributions, suggestions, and bug reports are welcome.
#
# ==============================================================================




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

    if [[ $# -ne 2 ]]; then
        echo "Error: Missing or incorrect arguments."
        echo "Usage: $0 <repo_owner> <repo_name>"
        exit 1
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


# Function to display repository activity
function repository_activity {

    local endpoint="repos/${REPO_OWNER}/${REPO_NAME}"

    local repo_data
    local commit_data

    repo_data="$(github_api_get "$endpoint")"

    if ! echo "$repo_data" | jq -e '.id != null' > /dev/null; then
        echo "Failed to fetch repository information."
        return 1
    fi

    commit_data="$(github_api_get "$endpoint/commits?per_page=1")"

    echo ""
    echo "========================================"
    echo "       Repository Activity Report"
    echo "========================================"

    echo "Default Branch : $(echo "$repo_data" | jq -r '.default_branch')"

    echo "Language       : $(echo "$repo_data" | jq -r '.language // "Unknown"')"

    echo "Open Issues/PRs: $(echo "$repo_data" | jq -r '.open_issues_count')"

    echo "Created On     : $(echo "$repo_data" | jq -r '.created_at')"

    echo "Last Push      : $(echo "$repo_data" | jq -r '.pushed_at')"

    if echo "$commit_data" | jq -e 'type == "array" and length > 0' > /dev/null; then

        echo "Last Author    : $(echo "$commit_data" | jq -r '.[0].commit.author.name')"

        echo "Commit Message : $(echo "$commit_data" | jq -r '.[0].commit.message')"

        echo "Commit Date    : $(echo "$commit_data" | jq -r '.[0].commit.author.date')"

    else
        echo "Latest commit information unavailable."
    fi

    echo "========================================"
}


# Function to display repository branch information
function branch_analysis {

    local endpoint="repos/${REPO_OWNER}/${REPO_NAME}/branches?per_page=100"
    local branch_data

    branch_data="$(github_api_get "$endpoint")"

    # Validate API response
    if ! echo "$branch_data" | jq -e 'type == "array"' > /dev/null; then
        echo "Failed to fetch branch information."
        return 1
    fi

    # Calculate branch counts
    local total_branches
    local protected_branches
    local unprotected_branches

    total_branches=$(echo "$branch_data" | jq 'length')

    protected_branches=$(echo "$branch_data" | jq '[.[] | select(.protected == true)] | length')

    unprotected_branches=$(echo "$branch_data" | jq '[.[] | select(.protected == false)] | length')

    # Display branch statistics
    echo ""
    echo "========================================"
    echo "         Branch Analysis Report"
    echo "========================================"
    echo "Total Branches       : $total_branches"
    echo "Protected Branches   : $protected_branches"
    echo "Unprotected Branches : $unprotected_branches"
    echo ""
    echo "Available Branches:"
    echo "----------------------------------------"

    echo "$branch_data" | jq -r '.[] | .name + (if .protected then " [Protected]" else " [Unprotected]" end)'

    echo "========================================"
}


# invalid github token 

function validate_token() {

    response=$(curl -s -o /dev/null -w "%{http_code}" \
        -H "Authorization: Bearer $TOKEN" \
        "$API_URL/user")

    if [[ "$response" == "401" ]]; then
        echo "Error: Invalid or expired GitHub token."
        exit 1
    elif [[ "$response" != "200" ]]; then
        echo "Error: Token validation failed. HTTP $response"
        exit 1
    fi

    echo "GitHub token validated successfully."
}



# invalid repository name 

function validate_repository() {

    response=$(curl -s -o /dev/null -w "%{http_code}" \
        -H "Authorization: Bearer $TOKEN" \
        "$API_URL/repos/$REPO_OWNER/$REPO_NAME")

    if [[ "$response" == "404" ]]; then
        echo "Error: Repository not found or inaccessible."
        exit 1
    elif [[ "$response" != "200" ]]; then
        echo "Error: Repository validation failed. HTTP $response"
        exit 1
    fi

    echo "Repository validated successfully."
}


# insuffiecient permission

function validate_permissions() {

    response=$(curl -s -o /dev/null -w "%{http_code}" \
        -H "Authorization: Bearer $TOKEN" \
        "$API_URL/repos/$REPO_OWNER/$REPO_NAME/collaborators")

    if [[ "$response" == "403" || "$response" == "404" ]]; then
        echo "Error: Collaborator access denied or unavailable."
        echo "Check token permissions and repository access."
        exit 1
    elif [[ "$response" != "200" ]]; then
        echo "Error: Permission validation failed. HTTP $response"
        exit 1
    fi

    echo "Collaborator access validated successfully."
}


# Main script


helper "$@"
validate_token
validate_repository
validate_permissions




echo "Listing users with read access to ${REPO_OWNER}/${REPO_NAME}..."
list_users_with_read_access

repository_statistics

repository_activity

branch_analysis
