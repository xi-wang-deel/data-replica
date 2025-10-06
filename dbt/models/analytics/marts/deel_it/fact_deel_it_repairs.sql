-- fact_deel_it_repairs

{{
  config(
    materialized = 'table',
    unique_key = 'repair_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with repairs as (

    select *
    from {{ ref('int_deel_it_repairs') }}

),

organizations as (

    select
        id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

users as (

    select
        user_id,
        coalesce(deel_hris_profile_uuid, deel_profile_uuid) as deel_profile_uuid,
        work_email,
        user_name
    from {{ ref('int_deel_it_users') }}

),



variants as (

    select
        id,
        product_id,
        sku,
        product_name,
        product_category
    from {{ ref('int_deel_it_variants') }}

),


final as (

    select
        -- IDs
        repairs.repair_id,
        repairs.public_id as repair_public_id,
        repairs.user_id,
        repairs.organization_id,
        repairs.warehouse_id,
        repairs.item_id,
        repairs.replacement_item_id,
        repairs.contract_id,
        repairs.assigned_user_id,

        -- Strings
        repairs.repair_status,
        organizations.organization_name,
        users.work_email as user_email,
        users.user_name,
        repairs.warehouse_name,
        repairs.item_public_id,
        repairs.serial_number,
        repairs.item_status,
        variants.product_name,
        variants.product_category,
        repairs.contract_type,

        -- Booleans
        repairs.is_cancelled,
        repairs.has_replacement_item,

        -- Dates
        repairs.created_date,
        repairs.status_updated_date,

        -- Timestamps
        repairs.cancelled_at,
        repairs.created_at,
        repairs.updated_at,
        repairs.status_updated_at,
        repairs.created_by,
        repairs.updated_by,

        -- Repair metrics (calculated in intermediate layer)
        repairs.repair_duration_days,
        repairs.repair_duration_hours

        -- TODO: Add billing context fields when fulfilment_bills is available


    from repairs
        left join organizations
            on repairs.organization_id = organizations.id
        left join users
            on repairs.user_id = users.user_id
        left join variants
            on repairs.variant_id = variants.id

)

select *
from final
