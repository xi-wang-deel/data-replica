from setuptools import setup

setup(
    name='data',
    version='0.1',
    packages=['orchestration', 'orchestration.utils', 'orchestration.dbt_cd', 'orchestration.dbt_cd.clean_dbt_test',
              'orchestration.dbt_test', 'orchestration.sql_lint', 'orchestration.adhoc_sql',
              'orchestration.looker_test'],
    url='',
    license='',
    author='elijahevans',
    author_email='',
    description='',
    install_requires=[
        'colorama',
    ],
    entry_points={
        'console_scripts': [
            'run_local_tests=orchestration.local_test_suite.run_local_tests:main',
        ],
    },
)
