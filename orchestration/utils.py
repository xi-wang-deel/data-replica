import os

PR_NUMBER = os.getenv('DRONE_PULL_REQUEST')
SCRIPT_PATH = os.path.dirname(os.path.realpath(__file__))
PR_ENDPOINT = 'https://api.github.com/repos/letsdeel/data/pulls/'
# GITHUB_HEADER = {'Authentication': 'token ' + github_auth_token}
PROD_DBS = ['transformation', 'analytics']
