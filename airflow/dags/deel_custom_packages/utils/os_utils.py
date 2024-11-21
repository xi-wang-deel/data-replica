import os
import inspect
import logging

log = logging.getLogger(__name__)


class OSUtils:

    @classmethod
    def remove_file(self, path: str) -> None:
        """
        Removes temporary files after processing.
        Args:
            path: The path to the file to be purged.

        Returns:
            None
        """
        log.info(f"Removing {path} from Airflow local storage.")
        os.remove(path=path)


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
