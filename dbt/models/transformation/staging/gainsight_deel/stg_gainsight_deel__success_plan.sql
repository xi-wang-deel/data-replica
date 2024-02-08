-- stg_gainsight_deel__success_plan.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as success_plan_id,
        created_by_id as creator_id,
        owner_id,
        success_plan_type_id,
        company_id,
        status_id,
        vitaly_entity_id_gc as entity_id,

        -- Strings
        name as success_plan_name,
        country_gc as success_plan_country,
        entity_name_gc as entity_name,
        'https://deel.eu.gainsightcloud.com/v1/ui/successplan#/single/details/' || success_plan_id as success_plan_url,
        prmpim_email_gc as prmpim_email,
        prm_1_email_gc as prm_1_email,
        prm_2_email_gc as prm_2_email,
        pim_1_email_gc as pim_1_email,
        pim_2_email_gc as pim_2_email,

        -- Numbers
        closed_won_objective_count,
        open_objective_count,
        closed_lost_objective_count,
        open_task_count,
        total_objective_count,
        closed_task_count,
        of_gp_gc as employees_onboarded_gp,
        of_eors_gc as employees_onboarded_eor,
        of_hris_gc as employees_onboarded_hris,
        of_ics_gc as employees_onboarded_ics,
        of_shield_gc as employees_onboarded_shield,
        of_peo_gc as employees_onboarded_peo,
        of_usp_gc as employees_onboarded_usp,
        percent_complete as percent_complete,

        -- Booleans
        is_overdue,

        -- Timestamps
        start_date::date as start_date,
        due_date::date as due_date,
        created_date::date as created_date,
        closed_date::date as closed_date,
        actual_go_live_date_gc::date as actual_go_live_date,
        planned_go_live_date_gc::date as planned_go_live_date,

        -- Timestamps
        created_date as created_at,
        modified_date as updated_at,
        _fivetran_synced

    from {{ source('gainsight_customer_success', 'success_plan') }}
    where _fivetran_deleted = false
)

select *
from final
