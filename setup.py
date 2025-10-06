from setuptools import setup, find_packages

setup(
    name="data",
    version="0.1",
    packages=find_packages(),
    author="Data Platform",
    author_email="data-platform@deel.com ",
    description="Data Platform packages",
    install_requires=[
        "colorama",
    ],
    package_data={
        'orchestration.erd_generator': ['sql_queries/*.sql'],
    },
    include_package_data=True,
    entry_points={
        "console_scripts": [
            "run_local_tests=orchestration.local_test_suite.run_local_tests:main",
            "run_dbt_nodes=orchestration.run_dbt_nodes_pkg.run_dbt_nodes:main",
            "run_dbt_checks=orchestration.run_dbt_checks_pkg.run_dbt_checks:main",
            "generate_stg_files=orchestration.generate_stg_files_pkg.generate_stg_files:main",
            "generate_erd=orchestration.erd_generator.erd_generator:main",
            "generate_pdh_files=orchestration.generate_pdh_files.generate_pdh_files:main",
            "looker_test_suite=orchestration.looker_suite.looker_suite:main",
            "dev_vs_prod_comparison = orchestration.dev_vs_prod_comparison.dev_vs_prod_comparison:main"
        ],
    },
)
