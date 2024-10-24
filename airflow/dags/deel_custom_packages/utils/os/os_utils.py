import os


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
        os.remove(path=path)
