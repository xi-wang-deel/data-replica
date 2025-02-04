import sys
from .logging_operations import log
from .common_functions import run_command, is_app_installed
from .file_operations import generate_env_file


def check_brew():
    """Check if Homebrew is installed, if not, install it."""
    try:
        run_command("which brew >/dev/null 2>&1")
        log.info("Homebrew is already installed.")
    except Exception:
        log.info("Homebrew not found, installing...")
        run_command(
            '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
        )


def uninstall_docker():
    """Uninstall Docker if it is installed."""
    try:
        log.info("Uninstalling Docker...")
        run_command(
            "brew list --formula | grep -E '^docker' | xargs -I {} brew uninstall --force {}"
        )
        run_command(
            "brew list --cask | grep -E '^docker' | xargs -I {} brew uninstall --cask --force {}"
        )
    except Exception as e:
        log.info(f"Error cleaning Docker: {e}")


def uninstall_rancher():
    """Uninstall Rancher if it is installed."""
    try:
        log.info("Uninstalling Rancher...")
        run_command(
            "brew list --cask | grep -E '^rancher' >/dev/null 2>&1 && brew uninstall --cask --force rancher"
        )
        log.info("Uninstalled Rancher.")
    except Exception:
        log.info("Rancher not found, proceeding with installation.")


def install_rancher():
    """Install Rancher if it is not already installed."""

    if is_app_installed("Rancher Desktop"):
        log.info("Rancher is already installed. Skipping installation.")
        return
    log.info("Rancher not found, installing...")
    run_command("brew install --cask rancher", output_console=True)
    log.info("Installed Rancher.")


def install_docker_compose():
    uninstall_docker()
    log.info("Installing Docker Compose...")
    run_command("brew install docker-compose")


def setup_docker():
    """Setup the docker environment for running the airflow locally."""
    user_input = input(
        """
        Setup Docker environment for running Airflow locally.

        This script will:
        1. Install Brew, if not installed
        2. Install Rancher Desktop, if not installed
        3. Uninstall Docker cask and formulae if installed with brew
        4. Install Docker Compose
        5. Generate the .env file, if it does not exist.

        Do you want to proceed? (y/n): """
    )
    if user_input.lower() != "y":
        sys.exit(1)
    else:
        check_brew()
        install_rancher()
        install_docker_compose()
        generate_env_file()
        log.info("Docker environment setup completed successfully.")


if __name__ == "__main__":
    setup_docker()
