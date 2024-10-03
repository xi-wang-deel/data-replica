import os
import argparse
import logging

from ml.contractors_withdrawal_forecast.infer import Infer
from ml.contractors_withdrawal_forecast.train import Train

logger = logging.getLogger()

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "-i",
        "--infer",
        help="If specified, will run inference for parameters define in config.py."
    )
    parser.add_argument(
        "-t",
        "--train",
        help="If specified, will train models for parameters define in config.py."
    )
    parser.add_argument(
        "--snowflake_username",
        help="Snowflake DB username."
    )
    parser.add_argument(
        "--snowflake_password",
        help="Snowflake DB password."
    )
    parser.add_argument(
        "--snowflake_private_key_path",
        help="Snowflake DB Private Key File Path."
    )
    parser.add_argument(
        "--snowflake_account",
        help="Snowflake DB account."
    )
    parser.add_argument(
        "--snowflake_warehouse",
        help="Snowflake DB Warehouse"
    )
    parser.add_argument(
        "--snowflake_role",
        help="Snowflake DB role"
    )
    parser.add_argument(
        "--s3_models_path",
        help="S3 Path to the ML Model pickle files"
    )

    args = parser.parse_args()

    snowflake_credentials = {
        "username": os.environ.get("ML_SNOWFLAKE_USERNAME", args.snowflake_username),
        "password": os.environ.get("ML_SNOWFLAKE_PASSWORD", args.snowflake_password),
        "private_key_path": os.environ.get("ML_SNOWFLAKE_PRIVATE_KEY_PATH", args.snowflake_private_key_path),
        "account": os.environ.get("ML_SNOWFLAKE_ACCOUNT", args.snowflake_account),
        "warehouse": os.environ.get("ML_SNOWFLAKE_WAREHOUSE", args.snowflake_warehouse),
        "role": os.environ.get("ML_SNOWFLAKE_ROLE", args.snowflake_role)
    }

    s3_models_path = os.environ.get("ML_S3_MODELS_PATH", args.s3_models_path)

    if args.infer:
        model_infer = Infer(
            snowflake_credentials=snowflake_credentials,
            s3_models_path=s3_models_path
        )
        model_infer.run()
    elif args.train:
        model_trainner = Train(snowflake_credentials)
        model_trainner.run()
    else:
        logger.error("Please provide either --train or --infer")
