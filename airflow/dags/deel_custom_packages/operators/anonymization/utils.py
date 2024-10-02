from nltk.corpus import wordnet
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.airflow_utils import is_prod
from typing import Dict, List
import nltk
import json
import random
import os
import yaml
nltk.download("wordnet")


def get_random_verbs(count: int = 3) -> str:
    """
    generates hyphen-separated string of verbs
    """
    verbs = []
    while len(verbs) < count:
        synsets = list(wordnet.all_synsets("v"))
        random_synset = random.choice(synsets)
        lemma = random_synset.lemmas()[0]
        verb = lemma.name().replace("_", "-")
        if verb not in verbs:
            verbs.append(verb)

    return "-".join(verbs)


def get_or_create_table_salt(table_name):
    """
    Gets table salt from the ANONYMIZATION_TABLE_SALTS AWS secret. Creates and returns a salt if it does not exist.
    """
    secret_id = "ANONYMIZATION_TABLE_SALTS"
    log.info(f"working on table: {table_name}")
    all_table_salts = Secrets.get_secret(secret_id=secret_id)
    all_table_salts_dict = json.loads(all_table_salts)
    table_salt = all_table_salts_dict.get(table_name.upper())
    if table_salt:
        return table_salt
    elif is_prod():
        all_table_salts_dict[table_name.upper()] = get_random_verbs()
        return Secrets.create_or_update_secret(secret_id=secret_id, new_value=all_table_salts_dict)
    else:
        raise Exception(f"Could not find table salt for {table_name}.")


def load_custom_transformations(schema_name: str, table_name: str) -> List[Dict]:
    """
    Load the table custom transformations from the YAML file if it exists.
    """
    custom_columns = []
    current_dir = os.path.dirname(os.path.abspath(__file__))
    abs_config_path = os.path.join(current_dir, f"transformation/deel/{schema_name.lower()}/{table_name.lower()}.yaml")

    if not os.path.exists(abs_config_path):
        log.info(
            f"There are no custom transformations for {schema_name}.{table_name}"
            f"The path {abs_config_path} does not exist.")
        return []

    with open(abs_config_path, 'r') as file:
        transformation_data = yaml.safe_load(file)
        for table in transformation_data:
            if table.get("name").lower() == table_name.lower():
                for column in table.get("columns", []):
                    custom_columns.append({
                        "name": column.get("name"),
                        "sql": column.get("sql"),
                        "policy": column.get("policy")
                    })

    return custom_columns
