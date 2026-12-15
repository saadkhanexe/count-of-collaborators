# GitHub Repository Auditor

A lightweight Bash-based command-line utility for auditing GitHub repositories using the GitHub REST API.

The tool provides insights into repository collaborators, access permissions, repository statistics, commit activity, and branch information. It also includes validation and error handling to ensure reliable execution.

## Features

- List collaborators with read access.
- Retrieve repository statistics.
- Analyze repository activity.
- Retrieve branch information.
- Validate command-line arguments.
- Validate GitHub authentication tokens.
- Verify repository existence and accessibility.
- Detect insufficient collaborator access permissions.
- Handle API errors with meaningful error messages.

## Technologies Used

- Bash / Shell Scripting
- GitHub REST API
- cURL
- jq
- JSON
- Git and GitHub
- Linux

## Prerequisites

Ensure the following tools are installed on your system:

- Bash
- Git
- cURL
- jq
- GitHub Personal Access Token (PAT)

For Ubuntu/Debian-based systems:

```bash
sudo apt update
sudo apt install git curl jq -y
```

## Installation

Clone the repository:

```bash
git clone https://github.com/saadkhanexe/count-of-collaborators.git
```

Navigate to the project directory:

```bash
cd count-of-collaborators
```

Provide execution permission:

```bash
chmod +x list-users.sh
```

## Authentication

Generate a GitHub Personal Access Token from your GitHub account settings with the necessary repository access permissions.

Configure your credentials using environment variables:

```bash
export username="your_github_username"
read -rsp "GitHub Token: " token
export token
echo
```

Never hardcode your GitHub token in the script or commit credentials to a repository.

## Usage

Execute the script using the repository owner and repository name as arguments:

```bash
./list-users.sh <repository_owner> <repository_name>
```

### Example

```bash
./list-users.sh saadkhanexe TourismManagementSystem
```

The script validates the provided credentials and repository before retrieving audit information.

## Error Handling

| Scenario | Behaviour |
|---|---|
| Missing arguments | Displays correct command usage |
| Invalid or expired token | Displays authentication error |
| Invalid repository | Displays repository not found or inaccessible |
| Insufficient permissions | Displays repository access error |
| Unexpected API response | Displays HTTP status code |

GitHub may return HTTP 404 for inaccessible private repositories and HTTP 403 for rate-limited requests.

## Project Structure

```text
count-of-collaborators/
├── list-users.sh
├── README.md
└── .gitignore
```

## GitHub API Endpoints

The project uses the GitHub REST API to retrieve repository information.

Base URL:

```text
https://api.github.com
```

Key endpoints:

| Endpoint | Purpose |
|---|---|
| `/user` | Token validation |
| `/repos/{owner}/{repo}` | Repository information and validation |
| `/repos/{owner}/{repo}/collaborators` | Collaborator access information |

## Development Workflow

This project follows a feature-branch-based development workflow.

1. Pull the latest changes from the main branch.
2. Create a feature branch.
3. Implement and test changes.
4. Commit and push the feature branch.
5. Create a Pull Request.
6. Review and merge approved changes.
7. Synchronize the local main branch.

## Future Roadmap

- [ ] Inactive branch detection
- [ ] Repository health scoring
- [ ] Detailed collaborator permission auditing
- [ ] Branch protection auditing
- [ ] Stale Pull Request detection
- [ ] GitHub API rate limit monitoring
- [ ] Automated API request retries
- [ ] JSON and CSV report generation
- [ ] GitHub Actions integration
- [ ] Automated testing
- [ ] Docker support

## Contributing

Contributions, feature suggestions, and bug reports are welcome.

Create a feature branch and submit a Pull Request describing the proposed changes.

## Author

**Saad Ahmed Khan**

GitHub: [saadkhanexe](https://github.com/saadkhanexe)# count-of-collaborators
This is a basic shell scripting file which will tell the number of collaborators assigned to a project
