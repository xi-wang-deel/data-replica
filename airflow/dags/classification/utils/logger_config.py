import logging


def get_logger(name: str) -> logging.Logger:
    """
    Returns a configured logger instance with consistent formatting.

    Args:
        name: Name of the logger (typically __name__ from calling module)

    Returns:
        logging.Logger: Configured logger instance
    """
    logger = logging.getLogger(name)

    # Only add handlers if logger doesn't already have them
    if not logger.handlers:
        # Set default level
        logger.setLevel(logging.INFO)

        # Create console handler and set format
        handler = logging.StreamHandler()
        formatter = logging.Formatter(
            "%(asctime)s - %(name)s - %(levelname)s - %(message)s",
            datefmt="%Y-%m-%d %H:%M:%S"
        )
        handler.setFormatter(formatter)
        logger.addHandler(handler)

    return logger
