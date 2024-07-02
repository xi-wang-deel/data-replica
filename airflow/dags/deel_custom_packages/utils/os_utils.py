import os
import inspect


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
