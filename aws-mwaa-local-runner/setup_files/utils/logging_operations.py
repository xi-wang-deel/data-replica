import logging

FORMAT = "[ %(levelname)s ] %(asctime)s [%(funcName)s] - %(message)s"
logging.basicConfig(format=FORMAT, datefmt="%H:%M:%S", level=logging.INFO)
log = logging.getLogger(__name__)
