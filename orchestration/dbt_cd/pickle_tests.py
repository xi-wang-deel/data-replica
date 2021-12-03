import os
import json
import pickle

DBT_DIR = os.getenv('DBT_PROFILES_DIR')


def main():

    # Get the dbt manifest
    data = get_manifest()

    # Take all tables with a test
    models_to_test = get_test_models(data)

    # pickle the models for later use
    filename = DBT_DIR + '/models_to_test.pickle'
    with open(filename, 'wb') as f:
        pickle.dump(models_to_test, f)

    return


def get_manifest():
    """
    Get manifest json
    """
    manifest_path = DBT_DIR + '/target/manifest.json'
    with open(manifest_path) as f:
        data = json.load(f)
        
    return data


def get_test_models(data) -> set:
    """Filter dbt models with tests"""
    models = set()
    for node in data['nodes'].keys():
        if node.split(".")[0] == 'test':
            [models.update(ref) for ref in data['nodes'][node]['refs']]

    return models


def pickel_obj(filename: str, obj: any):
    """Pickle an object"""
    with open(filename, 'wb') as f:
        pickle.dump(obj, f)


if __name__ == '__main__':
    main()