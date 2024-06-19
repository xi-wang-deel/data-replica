from nltk.corpus import wordnet
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.aws_utils import Secrets
import nltk
import json
import random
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
    else:
        all_table_salts_dict[table_name.upper()] = get_random_verbs()
        return Secrets.create_or_update_secret(secret_id=secret_id, new_value=all_table_salts_dict)
