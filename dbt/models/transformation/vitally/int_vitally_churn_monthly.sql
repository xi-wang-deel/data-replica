{{ config(
    materialized = 'incremental',
    schema = 'vitally',
    unique_key = 'vitally_churn_monthly_id',
    on_schema_change = 'append_new_columns',
    tags = ['daily', 'adhoc']
) }}

with monthly_records as ( -- group data by month and utilize count_rows field to find most frequent combination of records
    select
        date_trunc(month, date) as month,
        organization_id,
        churned_reason,
        churned_sub_reason,
        churned_addressable,
        count(*) as count_rows
    from {{ ref('int_vitally_churn_daily') }}

    {% if is_incremental() %}
      where month >= (select max(month) from {{ this }})
    {% endif %}

    group by 1, 2, 3, 4, 5
    qualify row_number() over (partition by month,organization_id order by count_rows desc) = 1
)

select
    {{ dbt_utils.surrogate_key(['month', 'organization_id']) }} as vitally_churn_monthly_id,
    month,
    organization_id,
    churned_reason,
    churned_sub_reason,
    churned_addressable
from
    monthly_records
