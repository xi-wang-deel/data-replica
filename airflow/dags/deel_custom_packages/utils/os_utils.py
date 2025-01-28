from typing import List
import os
import shutil
import inspect
import logging
import glob

log = logging.getLogger(__name__)


class OSUtils:

    @staticmethod
    def remove_file(path: str) -> None:
        """
        Removes temporary files after processing.
        Args:
            path: The path to the file to be purged.

        Returns:
            None
        """
        log.info(f"Removing {path} from Airflow local storage.")
        os.remove(path=path)

    @staticmethod
    def remove_directory(path: str) -> None:
        """
        Removes temporary directories after processing.
        Args:
            path: The path to the directory to be purged.

        Returns:
            None
        """
        log.info(f"Removing {path} from Airflow local storage.")
        shutil.rmtree(path, ignore_errors=True)

    @staticmethod
    def list_files(path: str, pattern: str = "*") -> list:
        """
        Lists files in a directory with an optional pattern for filtering.
        Args:
            path (str): The directory path.
            pattern (str): Optional Glob pattern to filter files (default is '*' for all files).

        Returns:
            list: A list of file paths matching the pattern.
        """
        # Check if the path is a valid directory
        if not os.path.isdir(path):
            raise ValueError(f"The path '{path}' is not a valid directory.")

        # Use glob to match files based on the pattern
        search_pattern = os.path.join(path, pattern)
        files = glob.glob(search_pattern)

        # Filter only files (exclude directories if any)
        files = [f for f in files if os.path.isfile(f)]
        log.info(f"Found: {len(files)} files, matching the pattern: {search_pattern}")
        return files


def get_current_folder_path():
    caller_filename = inspect.stack()[1].filename
    caller_folder = os.path.dirname(os.path.abspath(caller_filename))

    return caller_folder


def get_current_folder_name():
    """
    gets the folder name of the file where this funtion is called
    """
    caller_filename = inspect.stack()[1].filename
    caller_folder = os.path.dirname(os.path.abspath(caller_filename))
    folder_name = os.path.basename(caller_folder)
    return folder_name


def create_directory(directory_path):
    if not os.path.exists(directory_path):
        os.makedirs(directory_path)
        log.info(f"Directory '{directory_path}' created successfully.")
    else:
        log.info(f"Directory '{directory_path}' already exists.")


def delete_files(file_patterns: List[str], directory: str = "/tmp"):
    """
    Deletes files with the given pattern from the given directory, defaults to /tmp.
    """
    files = []
    for pattern in file_patterns:
        pattern = os.path.join(directory, pattern)
        files += glob.glob(pattern)

    if files:
        for file_path in files:
            try:
                os.remove(file_path)
                log.info(f"Deleted: {file_path}")
            except FileNotFoundError:
                log.info(f"File {file_path} not found. Skipping...")
            except Exception as e:
                raise OSError(f"Failed to delete file {file_path}. Error: {e}")
    else:
        log.info(f"No files found with patterns {file_patterns} in the {directory} directory.")
