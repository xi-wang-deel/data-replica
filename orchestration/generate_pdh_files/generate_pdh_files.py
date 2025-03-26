import os
import yaml
import logging
import argparse


def create_pdh_feature_directories(folder_path: str) -> None:
    os.makedirs(folder_path, exist_ok=True)
    os.makedirs(f"{folder_path}/_model_descriptions", exist_ok=True)


def generate_pdh_sql_model_file(folder_path, feature_name: str) -> None:
    file_full_name = f"{folder_path}/int_pdh_feature_{feature_name}.sql"
    sql_content = f"""-- int_pdh_feature_{feature_name}.sql

{{{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}}}

with spine as (
    select *
    from {{{{ ref('int_pdh_daily_organization_spine') }}}}
    {{% if is_incremental() %}} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{{{ this }}}}) --noqa
    {{% endif %}} --noqa
),

feature_specific_logic_cte as (
-- include here the logic that is specific to the feature.
-- should contain the organization_id and some dates
),

joined as (
    -- join the two previous CTEs together with the correct join condition
    -- This CTE should be at the organization_id | reporting_date grain
    select
        spine.reporting_date,
        spine.organization_id
    from spine
        left join feature_specific_logic_cte
),

adoption_metric as (
    -- define adoption metric here
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        '' as metric_category, -- replace here metric category
        '' as metric_name, -- replace here metric name
        null::numeric(38, 6) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{{{ ref('int_product_features') }}}} as pf
            on pf.feature_name = '{feature_name}'
),

final as (
    select
        {{{{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name',
        'metric_category']) }}}} as unique_key,
        *
    from adoption_metric
)

select *
from final
"""
    with open(file_full_name, 'w') as f:
        f.write(sql_content)
    logging.info(f"Created file {file_full_name}")


def generate_pdh_yml_model_file(folder_path, feature_name, group):
    full_file_name = f"{folder_path}/_model_descriptions/int_pdh_feature_{feature_name}.yml"
    yml_content = {
        'version': 2,
        'models': [
            {
                'name': f'int_pdh_feature_{feature_name}',
                'config': {
                    'group': group,
                    'contract': {
                        'enforced': True
                    }
                },
                'columns': [
                    {
                        'name': 'unique_key',
                        'data_type': 'string',
                        'data_tests': ['unique', 'not_null']
                    },
                    {
                        'name': 'reporting_date',
                        'data_type': 'date'
                    },
                    {
                        'name': 'organization_id',
                        'data_type': 'string'
                    },
                    {
                        'name': 'feature_category',
                        'data_type': 'string'
                    },
                    {
                        'name': 'feature_name',
                        'data_type': 'string',
                        'tests': [
                            {
                                'relationships': {
                                    'to': 'ref(\'int_product_features\')',
                                    'field': 'feature_name'
                                }
                            }
                        ]
                    },
                    {
                        'name': 'metric_category',
                        'data_type': 'string',
                        'tests': [
                            {
                                'relationships': {
                                    'to': 'ref(\'stg_data_team__feature_metric_types\')',
                                    'field': 'metric_category'
                                }
                            }
                        ]
                    },
                    {
                        'name': 'metric_name',
                        'data_type': 'string'
                    },
                    {
                        'name': 'metric_value',
                        'data_type': 'numeric(38, 6)'
                    },
                    {
                        'name': 'feature_metric_status',
                        'data_type': 'string'
                    },
                    {
                        'name': 'is_observed',
                        'data_type': 'boolean'
                    }
                ]
            }
        ]
    }
    with open(full_file_name, 'w') as outfile:
        yaml.dump(yml_content, outfile, default_flow_style=False, sort_keys=False)
    logging.info(f"Created file {full_file_name}")


def create_pdh_feature_template_files(feature_name: str, feature_category: str, group: str) -> None:
    logging.basicConfig(level=logging.INFO)
    base_dbt_path = 'dbt'
    product_features_path = f"{base_dbt_path}/models/transformation/intermediate/core/product_data_hub/features"
    folder_path = f"{product_features_path}/{feature_category}"

    create_pdh_feature_directories(folder_path=folder_path)
    generate_pdh_sql_model_file(folder_path=folder_path, feature_name=feature_name)
    generate_pdh_yml_model_file(folder_path=folder_path, feature_name=feature_name, group=group)


feature_name = 'test_feature_name'
feature_category = 'test_feature_category'
group = 'data_platform'


def main():
    parser = argparse.ArgumentParser(description="Generate yml and sql files for a PDH feature")

    parser.add_argument(
        "-f",
        "--feature-name",
        type=str,
        required=True,
        help="""Name of the feature in transformation.seed.product_features_attributes""",
    )
    parser.add_argument(
        "-c",
        "--feature-category",
        type=str,
        required=True,
        help="""Category of the feature in transformation.seed.product_features_attributes""",
    )

    parser.add_argument(
        "-g",
        "--group",
        type=str,
        required=True,
        help="""Github team that is owner of the model. Should be in dbt/models/groups.yml""",
    )

    args = parser.parse_args()
    create_pdh_feature_template_files(feature_name=args.feature_name,
                                      feature_category=args.feature_category,
                                      group=args.group)


if __name__ == "__main__":
    main()
