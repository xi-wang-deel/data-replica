import logging
import looker_sdk
from looker_sdk import models
from termcolor import colored

from orchestration.utils.secrets import (
    PR_NUMBER,
    LOOKER_USERS,
)

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)
log = logging.getLogger(__name__)
sdk = looker_sdk.init40()

PROJECT_ID = "deel"
DB_ATT = "analytics_db"
DB_ATT_ID = "14"
SPECTACLES_TESTS = ["lookml", "content", "sql"]  # 'assert'
USER_ID = str()


def open_looker_user(USER_ID: str) -> None:
    """Set the db user attribute value to open"""
    user_att_val = sdk.set_user_attribute_user_value(
        USER_ID, DB_ATT_ID, body=models.WriteUserAttributeWithValue(value="open")
    )
    assert user_att_val.value == "open"
    return


def main():
    global USER_ID

    pr_db = f"PR{PR_NUMBER}_ANALYTICS"

    drone_users = sdk.search_users_names(pattern="drone%")
    for user in drone_users:
        user_name = user.first_name
        USER_ID = user.id

        if user_name not in LOOKER_USERS:
            log.warning(
                colored(f"Picked up invalid user: {user_name}. Try rebasing", "yellow")
            )
            continue

        log.info(f"Checking User {user_name}")

        user_val = sdk.user_attribute_user_values(
            USER_ID, user_attribute_ids=models.DelimSequence([int(DB_ATT_ID)])
        )[0]

        assert user_val.name == DB_ATT
        if not user_val.value == "open":
            if user_val.value == "ANALYTICS" or user_val.value == pr_db:
                log.info(f"Opening User {user_name}")
                open_looker_user(USER_ID)
            continue


if __name__ == "__main__":
    main()
