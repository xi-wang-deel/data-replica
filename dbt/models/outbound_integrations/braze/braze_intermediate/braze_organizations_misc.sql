-- braze_organizations_misc.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}

with organizations as (
    select * from {{ ref('dim_organization') }}
),

workflows as (
    select distinct organization_id
    from {{ ref('deel_hr_workflows') }}
),

time_off_requests as (
    select distinct organization_id
    from {{ ref('time_off_requests') }}
),

invoices as (
    select distinct organization_id
    from {{ ref('int_child_invoices') }}
    where is_paid

    union

    select distinct organization_id
    from {{ ref('int_payment_statements') }}
    where is_paid

    union

    select distinct organization_id
    from {{ ref('int_refund_statements') }}
    where is_paid
),

embedded_payroll as (
    select distinct organization_id
    from {{ ref('dim_gp_entities') }}
    where has_embedded_payroll_enabled
),

products_of_interest as (
    select * from {{ ref('dim_products_of_interests') }}
),

application_survey_submissions as (
    select * from {{ ref('fact_application_survey_submissions') }}
),

eor_contracts as (
    select * from {{ ref('int_eor_contracts') }}
),

survey_submissions_by_organization as (
    select
        organization_id,
        listagg(distinct application_name, ', ') within group (order by application_name) as survey_submission_list
    from application_survey_submissions
    group by 1
),

products_of_interest_by_organization as (
    select
        organization_id,
        listagg(distinct product_name, ', ') within group (order by product_name) as product_of_interest_list
    from products_of_interest
    group by 1
),

eor_hiring_objectives as (
    select
        organization_id,
        listagg(distinct hiring_objective, ', ') within group (order by hiring_objective) as eor_hiring_objectives_list
    from eor_contracts
    group by 1
),

deel_hr_activation as (
    select
        organization_id,
        setup_date as dhr_setup_date,
        aha_date as dhr_aha_date,
        habit_date as dhr_habit_date
    from
        {{ ref('deel_hr_activation') }}
),

golden_deel as (
    select
        organization_id,
        is_golden_organization
    from
        {{ ref('golden_deel') }}
),

legal_entity_country as (
    select
        organization_id,
        listagg(distinct country_code, ' | ') within group (order by country_code) as legal_entity_country_list
    from {{ ref('dim_legal_entity') }}
    group by 1
),

revenue_generating_products as (
    select feature_name
    from
        {{ ref('dim_product_features') }}
    where
        is_revenue_generating
),

recomendation_engine as (
    select *
    from
        {{ ref('product_recs') }}
    where
        adoption_status = 'no_adoption'
),


recomendation_engine_filtered as (
    select
        prod_recs.organization_id,
        prod_recs.product,
        row_number() over (partition by prod_recs.organization_id order by prod_recs.recommendation_score desc) as rec_rank
    from
        recomendation_engine as prod_recs
        inner join
            revenue_generating_products as rev_gen_prod
            on
                prod_recs.product = rev_gen_prod.feature_name
),

recomendation_engine_lists as (
    select
        organization_id,
        listagg(case when rec_rank = 1 then product end, ', ') within group (order by product) as recommended_product_list_1,
        listagg(case when rec_rank <= 2 then product end, ', ') within group (order by product) as recommended_product_list_2,
        listagg(case when rec_rank <= 3 then product end, ', ') within group (order by product) as recommended_product_list_3
    from
        recomendation_engine_filtered
    group by
        all
),

final as (
    select
        organizations.organization_id,
        time_off_requests.organization_id is not null as has_had_timeoff_request,
        workflows.organization_id is not null as has_used_workflows,
        invoices.organization_id is not null as has_paid_invoice,
        embedded_payroll.organization_id is not null as has_embedded_payroll_enabled,
        survey_submissions_by_organization.survey_submission_list,
        products_of_interest_by_organization.product_of_interest_list,
        eor_hiring_objectives.eor_hiring_objectives_list,
        deel_hr_activation.dhr_setup_date,
        deel_hr_activation.dhr_aha_date,
        deel_hr_activation.dhr_habit_date,
        golden_deel.is_golden_organization,
        legal_entity_country.legal_entity_country_list,
        recomendation_engine_lists.recommended_product_list_1,
        recomendation_engine_lists.recommended_product_list_2,
        recomendation_engine_lists.recommended_product_list_3
    from
        organizations
        left join time_off_requests
            on organizations.organization_id = time_off_requests.organization_id
        left join workflows
            on organizations.organization_id = workflows.organization_id
        left join invoices
            on organizations.organization_id = invoices.organization_id
        left join embedded_payroll
            on organizations.organization_id = embedded_payroll.organization_id
        left join survey_submissions_by_organization
            on organizations.organization_id = survey_submissions_by_organization.organization_id
        left join products_of_interest_by_organization
            on organizations.organization_id = products_of_interest_by_organization.organization_id
        left join eor_hiring_objectives
            on organizations.organization_id = eor_hiring_objectives.organization_id
        left join deel_hr_activation
            on organizations.organization_id = deel_hr_activation.organization_id
        left join golden_deel
            on organizations.organization_id = golden_deel.organization_id
        left join legal_entity_country
            on organizations.organization_id = legal_entity_country.organization_id
        left join recomendation_engine_lists
            on organizations.organization_id = recomendation_engine_lists.organization_id
)

select * from final
