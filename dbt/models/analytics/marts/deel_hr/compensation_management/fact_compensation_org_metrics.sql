-- fact_compensation_org_metrics

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    unique_key = 'organization_id',
    tags = ['daily']
  )
}}

with compensation_org_users as (

    select
        organization_id,
        organization_name,
        organization_default_currency,
        organization_custom_currency_count,
        is_using_custom_currencies,
        org_created_at,
        count(distinct user_id) as total_users,
        count_if(is_admin_user) as total_admin_users

    from {{ ref('int_deel_compensation_org_users') }}
    group by all
),

product_subscription as (
    select subscr.*
    from {{ ref('stg_deel_public__product_subscriptions') }} as subscr
        inner join {{ ref('stg_deel_public__products') }} as prod
            on
                subscr.product_id = prod.product_id
    where prod.key = 'compensation_management'
    qualify row_number() over (partition by subscr.organization_id order by subscr.created_at desc) = 1

),

compensation_planning as (

    select
        organization_id,
        count(distinct comp_cycle_id) as total_comp_cycles_created,
        count(case when comp_cycle_ended_at is not null then comp_cycle_id end) as total_comp_cycles_closed

    from {{ ref('int_deel_compensation_planning') }}
    group by all
),

job_architectures as (

    select
        organization_id,
        count(distinct job_architecture_id) as total_job_architectures,
        min(job_architecture_created_at) as first_job_architecture_created_at,
        count(distinct iff(csv_upload_action = 'create_job_architecture', csv_upload_id, null)) as total_job_architecture_creation_uploads,
        count(distinct iff(csv_upload_action = 'create_job_architecture' and is_csv_upload_successful = true, csv_upload_id, null))
            as total_successful_job_architecture_creation_uploads,
        count(distinct iff(csv_upload_action = 'update_job_architecture', csv_upload_id, null)) as total_job_architecture_updating_uploads,
        count(distinct iff(csv_upload_action = 'update_job_architecture' and is_csv_upload_successful = true, csv_upload_id, null))
            as total_successful_job_architecture_updating_uploads,
        min(iff(is_csv_upload_successful = true, csv_upload_created_at, null)) as first_successful_csv_upload

    from {{ ref('int_deel_compensation_job_architectures') }}
    group by all
),

final as (

    select
        compensation_org_users.*,
        coalesce(compensation_planning.total_comp_cycles_created, 0) as total_comp_cycles_created,
        coalesce(compensation_planning.total_comp_cycles_closed, 0) as total_comp_cycles_closed,
        coalesce(job_architectures.total_job_architectures, 0) as total_job_architectures,
        job_architectures.first_job_architecture_created_at,
        coalesce(job_architectures.total_job_architecture_creation_uploads, 0) as total_job_architecture_creation_uploads,
        coalesce(job_architectures.total_successful_job_architecture_creation_uploads, 0) as total_successful_job_architecture_creation_uploads,
        coalesce(job_architectures.total_job_architecture_updating_uploads, 0) as total_job_architecture_updating_uploads,
        coalesce(job_architectures.total_successful_job_architecture_updating_uploads, 0) as total_successful_job_architecture_updating_uploads,
        job_architectures.first_successful_csv_upload,
        product_subscription.status as subscription_status,
        product_subscription.min_seats_committed,
        product_subscription.min_period_committed,
        product_subscription.start_date as subscription_start_date,
        product_subscription.expiration_date as subscription_expiration_date,
        product_subscription.cancelled_at as subscription_cancelled_at

    from compensation_org_users
        left join compensation_planning on compensation_org_users.organization_id = compensation_planning.organization_id
        left join job_architectures on compensation_org_users.organization_id = job_architectures.organization_id
        left join product_subscription on compensation_org_users.organization_id = product_subscription.organization_id
)

select * from final
