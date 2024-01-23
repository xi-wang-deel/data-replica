-- salesforce_opportunities.sql comment

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

opportunities_daily as (
    select * from {{ ref('int_salesforce_opportunities_daily') }}
),

min_stage_names as (
    select
        opportunity_id,
        min(case when stage_name = 'Interest' then partition_date end) as min_interest_date,
        min(case when stage_name = 'Pre-Qualification' then partition_date end) as min_pre_qualification_date,
        min(case when stage_name = 'Evaluation' then partition_date end) as min_evaluation_date,
        min(case when stage_name like '%Proposal%' then partition_date end) as min_proposal_negotiation_date,
        min(case when stage_name = 'Mutual Agreement' then partition_date end) as min_mutual_agreement_date,
        min(case when stage_name = 'Onboarding' then partition_date end) as min_onboarding_date
    from opportunities_daily
    group by 1
),

final as (
    select
        od_opportunity_created.opportunity_owner_id as opportunity_owner_id_opportunity_creation,
        od_opportunity_created.opportunity_main_contact_id as opportunity_main_contact_id_opportunity_creation,
        od_opportunity_created.opportunity_sdr_owner_id as opportunity_sdr_owner_id_opportunity_creation,
        o.*,
        msn.min_interest_date,
        msn.min_pre_qualification_date,
        msn.min_evaluation_date,
        msn.min_proposal_negotiation_date,
        msn.min_mutual_agreement_date,
        msn.min_onboarding_date
    from
        opportunities as o

        left join min_stage_names as msn
            on o.opportunity_id = msn.opportunity_id

        left join opportunities_daily as od_opportunity_created
            on
                o.opportunity_id = od_opportunity_created.opportunity_id
                and o.opportunity_created_at::date = od_opportunity_created.partition_date

        left join opportunities_daily as od_sales_qualified
            on
                o.opportunity_id = od_sales_qualified.opportunity_id
                and o.sales_qualified_date = od_sales_qualified.partition_date

        left join opportunities_daily as od_opportunity_closed
            on
                o.opportunity_id = od_opportunity_closed.opportunity_id
                and o.opportunity_close_date = od_opportunity_closed.partition_date
)

select * from final
