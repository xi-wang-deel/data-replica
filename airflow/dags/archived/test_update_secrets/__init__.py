from datetime import datetime
from airflow.decorators import dag, task
from airflow.operators.python import get_current_context
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.os_utils import get_current_folder_name
import json
import nltk
from nltk.corpus import wordnet
import random
nltk.download('wordnet')

default_args = {
    "owner": "Martin",
    "depends_on_past": False,
    "start_date": datetime(2024, 5, 1),
    "params": {
        "table_name": "",
    }
}


@dag(
    dag_id=get_current_folder_name(),  # test_go_anywhere
    schedule=None,
    start_date=datetime(2024, 4, 19),
    default_args=default_args
)
def main():
    @task
    def get_table_salt():
        secret_id = "ANONYMIZATION_TABLE_SALTS"
        context = get_current_context()
        table_name = context["params"].get("table_name")
        log.info(f"working on table: {table_name}")
        all_table_salts = Secrets.get_secret(secret_id=secret_id)
        log.info(f"The original data type of the table salts is {type(all_table_salts)}")
        all_table_salts_dict = json.loads(all_table_salts)
        table_salt = all_table_salts_dict.get(table_name.upper())
        if table_salt:
            return table_salt
        else:
            verbs = []
            while len(verbs) < 3:
                synsets = list(wordnet.all_synsets('v'))
                random_synset = random.choice(synsets)
                lemma = random_synset.lemmas()[0]
                verb = lemma.name().replace('_', ' ')
                if verb not in verbs:
                    verbs.append(verb)
            all_table_salts_dict[table_name.upper()] = "-".join(verbs)
            Secrets.create_or_update_secret(secret_id=secret_id, new_value=all_table_salts_dict)

    get_table_salt()


main()
