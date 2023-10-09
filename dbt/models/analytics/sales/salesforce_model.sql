-- salesforce_model.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce']
) }}

with op_line_item as (
    select
        opportunity_id,
        sum(line_item_mrr_expected) as line_item_mrr_expected,
        sum(line_item_initial_mrr) as opportunity_initial_mrr,
        sum(case
                when product_code = 'DHR' then line_item_mrr_expected
            end) as hr_mrr_expected,
        max(iff(product_code = 'DHR', 1, 0)) as has_ever_hr_product,
        max(iff(product_code in ('MOB-EOR', 'MOB-SA'), 1, 0)) as has_mobility_product,
        sum(case
                when product_code in ('MOB-EOR', 'MOB-SA') then line_item_mrr_expected
            end) as mobility_mrr_expected
    from {{ ref('active_salesforce_opportunities_line_item') }}
    group by 1
),

users as (
    select
        user_id,
        user_name,
        region
    from {{ ref('active_salesforce_users') }}
    where is_active
),

pricebook_partnership_manager as (
    select
        partner_ref_code,
        partnership_manager,
        partner_priority,
        account_record_type
    from {{ ref('dim_partnerships_manager') }}
qualify row_number() over(partition by partner_ref_code order by partner_ref_code) = 1
),

otm as (
    select
        opportunity_id,
        team_member_name
    from {{ ref('sf_opportunity_team_member') }}
        where team_member_role = 'Partner Manager'
        and is_deleted = false
qualify row_number() over(partition by opportunity_id order by opportunity_id) = 1
),

atm as (
    select
        account_id,
        team_member_name
    from {{ ref('sf_account_team_member') }}
        where team_member_role = 'Partner Manager'
        and is_deleted = false
qualify row_number() over(partition by account_id order by account_id) = 1
)

select distinct
    -- LEADS SECTION
    l.lead_id,
    l.lead_created_date,
    l.lead_owner as lead_owner_id,
    l.lead_sdr as lead_sdr_owner,
    l.lead_email,
    l.lead_name,
    l.industry as lead_industry,
    l.job_title,
    l.lead_country_code,
    l.no_of_contractors,
    l.status,
    l.unqualified_reason,
    l.is_no_show,
    l.is_converted,
    l.converted_date,
    l.lead_source_details,
    l.lead_source_asset,
    iff(l.lead_id is not null, 1, 0) as demo_form_submitted,
    iff(l.first_demo_date is not null, 1, 0) as demo_booked,
    iff((l.first_demo_date is not null and not l.is_no_show and l.first_demo_date::timestamp <= current_timestamp), 1, 0) as demo_completed,
    iff(l.is_converted = true, 1, 0) as demo_converted,
    iff(l.opp_stage_name = 'Closed Won', 1, 0) as demo_closed,
    -- SHARED SECTION
    l.lead_source as lead_source,
    l.last_activity_date as lead_last_activity_date,
    o.potential_to_close,
    o.partner_stack_lead_key,
    o.lead_source as opp_lead_source,
    a.source as account_source,
    coalesce(l.lead_source,o.lead_source,a.source) as shared_source,
    case
        when shared_source is null
            then 'empty'
        when (shared_source ilike any('%inbound%', '%referral%') or
             shared_source in
                ('Inbound-Deel website',
                'Inbound-Partnerships',
                'Inbound-Self Signup',
                'Referral-Employee',
                'Inbound-Intercom',
                'Referral-Client',
                'Inbound-LinkedIn',
                'Referral-YC',
                'Inbound-Google',
                'Inbound-Webinar',
                'Referral - Alliances',
                'Intercom',
                'Inbound-Twitter',
                'LinkedIn/SN'))
            then 'inbound'
        when (shared_source ilike '%outbound%' or
             shared_source in
                ('Outbound-Amplemarket',
                'Outbound-SDR',
                'Outbound SDR',
                'Outbound-AE',
                'Outbound-Chilipiper Demo Booking',
                'Outbound-Apollo',
                'Apollo',
                'Calendly - Direct Booking',
                'Outbound-Alliance'))
            then 'outbound'
        else 'other'
    end as shared_source_group,
    case
        when least(ifnull(l.first_demo_date, '2999-01-01'),ifnull(o.first_demo_date, '2999-01-01')) = '2999-01-01'
            then null
        else least(ifnull(l.first_demo_date, '2999-01-01'),ifnull(o.first_demo_date, '2999-01-01'))
    end as shared_first_demo_date,
    lower(coalesce(l.partner_ref_code,o.partner_ref_code,a.partner_ref_code)) as shared_partner_ref_code,
    lower(l.partner_ref_code) as partner_lead_source_ref_code,
    coalesce(o.owner_id,l.lead_owner,a.owner_id) as shared_owner_id,
    coalesce(o.created_date,shared_first_demo_date,l.lead_created_date) as opp_created_or_demo_date,
    iff((o.opportunity_id is not null and (l.is_converted = true or o.is_sales_qualified = true)),true,false) as is_converted_or_sales_qualified,
    -- OPPORTUNITIES SECTION
    o.opportunity_id,
    o.created_date as opportunity_created_date,
    o.owner_id as opportunity_owner_id,
    op_own.user_name as opportunity_owner_name,
    op_own.region as opportunity_owner_region,
    o.sdr_owner as opportunity_sdr_owner,
    o.opportunity_name,
    o.stage_name,
    o.stage_name_aggregated,
    o.probability,
    o.is_sales_qualified,
    o.sales_qualified_date,
    o.is_closed,
    o.lead_source_details as opportunity_lead_source_details,
    o.close_date,
    o.is_won,
    o.type,
    o.fiscal,
    o.loss_reason,
    o.sub_loss_reason,
    o.offered_platform,
    o.closed_won_competitor_list,
    o.closed_lost_competitor_list,
    o.eor_pricing,
    o.eor_partner,
    o.expected_ftes,
    o.contractor_pricing,
    o.expected_contractors,
    o.expected_shield,
    o.ready_for_onboarding,
    o.onboarding_start_date,
    o.onboarding_completed_date,
    o.client_first_payment_date,
    o.amount,
    o.last_activity_date as opportunity_last_activity_date,
    oli.line_item_mrr_expected as total_sf_mrr_expected,
    oli.hr_mrr_expected as total_hr_mrr_expected,
    oli.mobility_mrr_expected as total_mobility_mrr_expected,
    oli.opportunity_initial_mrr,
    oli.has_ever_hr_product,
    oli.has_mobility_product,
    -- OPPORTUNITY TEAM MEMBER SECTION
    coalesce(pm.opportunity_team_partnership_manager, pricebook.partnership_manager) as opportunity_partnership_manager,
    coalesce(pm.opportunity_team_partnership_manager, pricebook.partnership_manager) as true_partner_manager,
    o.op_created_by_user_name,
    -- ACCOUNTS SECTION
    a.account_id,
    a.deel_organization_id,
    a.account_name,
    a.website,
    a.created_date as account_created_date,
    a.owner_id as account_owner_id,
    a.sdr_owner as account_sdr_owner,
    ssu_all.user_name as alliance_manager,
    ssa_all.account_name as alliance_account_name,
    a.csm_id,
    a.cs_customer_tier,
    a.experience_owner,
    a.account_type,
    bdr.user_name as bdr_account_owner,
    a.partner_subchannel,
    a.strategic_partner,
    a.is_reseller,
    a.partner_type,
    a.partner_channel,
    a.account_source_details,
    a.partner_priority,
    a.account_record_type,
    a.record_type_id,
    a.company_size_segment,
    a.company_segment,
    a.billing_country_code,
    a.industry as account_industry,
    a.specialities,
    a.initial_mrr,
    a.last_activity_date as account_last_activity_date,
    --ACCOUNT TEAM MEMBER SECTION
    atm.team_member_name as account_partnership_manager
from
    {{ ref('active_salesforce_accounts') }} as a  --dev_TRANSFORMATION.DBT_SALESFORCE.active_salesforce_accounts as a
    left join {{ ref('active_salesforce_opportunities') }} as o --dev_TRANSFORMATION.DBT_SALESFORCE.active_salesforce_opportunities as o
        on o.account_id = a.account_id
    left join users as ssu_all
        on ssu_all.user_id = a.alliance_manager_id
    left join users as bdr
        on bdr.user_id = a.bdr_account_owner_id
    left join users as op_own
        on op_own.user_id = o.owner_id
    left join {{ ref('active_salesforce_accounts') }} as ssa_all
        on a.alliance_source_account_id = ssa_all.account_id
    full outer join {{ ref('active_salesforce_leads') }} as l --TRANSFORMATION.DBT_SALESFORCE.active_salesforce_leads as l
        on l.opportunity_id = o.opportunity_id
    left join otm
        on o.opportunity_id = otm.opportunity_id
    left join atm
        on a.account_id = atm.account_id
    left join op_line_item as oli
        on o.opportunity_id = oli.opportunity_id
    left join pricebook_partnership_manager as ppm
        on ppm.partner_ref_code = a.partner_ref_code
            and ppm.account_record_type = 'Partner/Alliance'
    left join {{ ref('dim_partnerships_manager') }} as pm
        on pm.account_id = a.account_id
    left join {{ ref('dim_partnerships_manager') }} as pricebook
        on lower(coalesce(l.partner_ref_code, o.partner_ref_code, a.partner_ref_code)) = pricebook.partner_ref_code
            and pricebook.partner_ref_code is not null
            and pricebook.account_record_type = 'Partner/Alliance'
