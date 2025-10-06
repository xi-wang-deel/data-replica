import logging


def get_logger():
    """
    Returns a Python Logger with Default configurations.
    """
    return LogUtils().get_logger()


class LogUtils:
    """
    A class to prepare API logging.
    """

    def __init__(self) -> None:

        self.log_format = "[%(asctime)s] %(levelname)s in %(module)s: %(message)s"

        self.silenced_packages = [
            "werkzeug",
            "pdfminer",
            "openai",
            "httpx",
            "snowflake.connector",
        ]

        self.log_handler = logging.StreamHandler()
        self.log_formatter = logging.Formatter(self.log_format)

        self.log_handler.setFormatter(self.log_formatter)

        self.logger = logging.getLogger("contractors_withdrawal_forecast")
        self.logger.handlers.clear()
        self.logger.addHandler(self.log_handler)
        self.logger.setLevel(logging.INFO)

        self.__silence_default_packages()

    def __silence_default_packages(self):
        """
        Set external packages log level to WARNING by default
        """
        for package in self.silenced_packages:
            logging.getLogger(package).setLevel(logging.ERROR)

    def get_logger(self) -> logging.Logger:
        """
        Returns a Python Logger with Default configurations.
        """
        return self.logger
