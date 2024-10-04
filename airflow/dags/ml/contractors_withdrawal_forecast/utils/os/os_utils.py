import os
import shutil


class OsUtils:

    @classmethod
    def remove(self, path: str) -> None:
        """
        Removes temporary directories after processing.

        Args:
            path: The path to the directory to be purged.

        Returns:
            None
        """
        shutil.rmtree(path)

    @classmethod
    def remove_file(self, path: str) -> None:
        """
        Removes temporary files after processing.

        Args:
            path: The path to the file to be purged.

        Returns:
            None
        """
        os.remove(path=path)
