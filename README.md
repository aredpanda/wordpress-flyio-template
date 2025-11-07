# WordPress on Fly.io

A production-ready WordPress template for deploying to [Fly.io](https://fly.io) with separate web and database services.

## Features

- Separate WordPress and MariaDB services for independent scaling
- Docker Compose setup for local development
- One-command deployment via Makefile
- Secure secrets management
- Production-ready configuration

## Prerequisites

- [Docker](https://www.docker.com/get-started) and Docker Compose
- [Fly.io CLI](https://fly.io/docs/getting-started/installing-flyctl/)
- [Fly.io account](https://fly.io/app/sign-up) (free tier available)
- Git

## Quick Start

### 1. Clone or Fork

```bash
git clone <repository-url> my-wordpress-project
cd my-wordpress-project
```

### 2. Configure App Names

Edit `web/fly.toml`:
```toml
app = "your-unique-wordpress-app"
```

Edit `db/fly.toml`:
```toml
app = "your-unique-db-app"
```

> App names must be globally unique on Fly.io.

### 3. Test Locally

```bash
make local-up
```

WordPress available at http://localhost:8080

### 4. Deploy to Fly.io

```bash
flyctl auth login
make init-all
make deploy-all
make secrets-web
make secrets-db
```

Your site will be at `https://your-unique-wordpress-app.fly.dev`

## Usage

### Local Development

```bash
make local-up      # Start services
make local-down    # Stop services
make local-logs    # View logs
make local-clean    # Remove volumes
```

### Deployment

```bash
make deploy-all    # Deploy both services
make deploy-web    # Deploy WordPress only
make deploy-db     # Deploy database only
```

### Configuration

```bash
make secrets-web   # Set WordPress secrets
make secrets-db    # Set database secrets
make status-web    # Check WordPress status
make status-db     # Check database status
make logs-web      # View WordPress logs
make logs-db       # View database logs
```

### Custom App Names

```bash
make deploy-all WEB_APP=my-wordpress DB_APP=my-database
```

Or set environment variables:
```bash
export WEB_APP=my-wordpress
export DB_APP=my-database
```

## Project Structure

```
.
├── web/              # WordPress application
│   ├── Dockerfile
│   └── fly.toml
├── db/               # MariaDB database
│   ├── Dockerfile
│   └── fly.toml
├── docker-compose.yml # Local development
├── Makefile          # Commands
└── README.md
```

## Database Options

### Self-Hosted (Default)

The template includes MariaDB deployed on Fly.io alongside WordPress.

### External Providers

WordPress requires MySQL/MariaDB

To use an external database:

```bash
cd web
flyctl secrets set \
  WORDPRESS_DB_HOST=your-db-host.com \
  WORDPRESS_DB_USER=your-db-user \
  WORDPRESS_DB_PASSWORD=your-db-password \
  WORDPRESS_DB_NAME=your-db-name \
  --app your-wordpress-app
```

## CI/CD

An example GitHub Actions workflow is included but disabled by default.

**To enable:**

1. Rename: `mv .github/workflows/example.yml.example .github/workflows/example.yml`
2. Add secrets to GitHub: `FLY_API_TOKEN`, `FLY_WEB_APP`, `FLY_DB_APP`
3. Uncomment triggers in the workflow file

See `.github/workflows/README.md` for details.

## Persistent Storage

For production file uploads, create a Fly volume:

```bash
flyctl volumes create wordpress_data --size 3 --app your-wordpress-app
```

Then add to `web/fly.toml`:
```toml
[[mounts]]
  source = "wordpress_data"
  destination = "/var/www/html/wp-content/uploads"
```

## Troubleshooting

### App Name Already Exists

```bash
make init-all WEB_APP=my-unique-name-123 DB_APP=my-unique-db-123
```

### Database Connection Issues

- **Local**: Ensure `docker-compose up` is running
- **Production**: Check secrets: `flyctl secrets list --app your-app`
- Verify internal hostname: `your-db-app.internal`

### Deployment Issues

- Verify app names match in `fly.toml` files
- Check authentication: `flyctl auth whoami`
- View status: `make status-web` or `make status-db`

### Security Features

- No secrets committed to repository
- Credentials managed via Fly.io secrets
- Comprehensive `.gitignore` excludes sensitive files
- Template-safe placeholders only

## Environment Variables

**Local** (from `docker-compose.yml`):
- `WORDPRESS_DB_HOST=db`
- `WORDPRESS_DB_USER=wordpress`
- `WORDPRESS_DB_PASSWORD=wordpress`
- `WORDPRESS_DB_NAME=wordpress`

**Production** (set via Fly secrets):
```bash
make secrets-web
make secrets-db
```

## License

MIT License - see [LICENSE](LICENSE) for details.

---

**Note**: This is a template repository. Update app names and configure secrets before deploying to production.
