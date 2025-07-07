-- int_big_dot_course_product_mapping.sql

{{ config(
    materialized = 'view',
    schema = 'sales',
    tags = ['daily'],
    enabled = False
) }}

with big_dot_courses_base as (
    select *
    from {{ ref('stg_google_sheets_deel__big_dot_course_activity') }}
),

big_dot_parse as (
    select
        big_dot_courses_base.*,
        p.value as product_parsed
    from
        big_dot_courses_base,
        lateral split_to_table(big_dot_courses_base.product, ', ') as p
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['bdcb.unique_course_id', 'bdp.product_parsed']) }} as unique_key,
        bdcb.*,
        bdp.product_parsed
    from big_dot_courses_base as bdcb
        left join big_dot_parse as bdp
            on bdcb.unique_course_id = bdp.unique_course_id
)

select *
from final
