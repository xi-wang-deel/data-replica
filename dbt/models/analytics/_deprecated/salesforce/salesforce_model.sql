-- salesforce_model.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce'],
    enabled = false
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
        max(
            iff(product_code in ('MOB-EOR', 'MOB-SA'), 1, 0)
        ) as has_mobility_product,
        sum(case
            when
                product_code in (
                    'MOB-EOR', 'MOB-SA'
                ) then line_item_mrr_expected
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
    qualify
        row_number() over (
            partition by partner_ref_code order by partner_ref_code
        ) = 1
),

otm as (
    select
        opportunity_id,
        team_member_name
    from {{ ref('sf_opportunity_team_member') }}
    where
        team_member_role = 'Partner Manager'
        and is_deleted = false
    qualify
        row_number() over (
            partition by opportunity_id order by opportunity_id
        ) = 1
),

atm as (
    select
        account_id,
        team_member_name
    from {{ ref('sf_account_team_member') }}
    where
        team_member_role = 'Partner Manager'
        and is_deleted = false
    qualify row_number() over (partition by account_id order by account_id) = 1
)

select distinct
    -- LEADS SECTION
    leads.lead_id,
    leads.lead_created_date,
    leads.lead_owner as lead_owner_id,
    leads.lead_sdr as lead_sdr_owner,
    leads.lead_email,
    leads.lead_name,
    leads.industry as lead_industry,
    leads.job_title,
    leads.lead_country_code,
    leads.no_of_contractors,
    leads.status,
    leads.unqualified_reason,
    leads.is_no_show,
    leads.is_converted,
    leads.converted_date,
    leads.lead_source_details,
    leads.lead_source_asset,
    iff(leads.lead_id is not null, 1, 0) as demo_form_submitted,
    iff(leads.first_demo_date is not null, 1, 0) as demo_booked,
    iff(
        (
            leads.first_demo_date is not null
            and not leads.is_no_show
            and leads.first_demo_date::timestamp <= current_timestamp
        ),
        1,
        0
    ) as demo_completed,
    iff(leads.is_converted = true, 1, 0) as demo_converted,
    iff(leads.opp_stage_name = 'Closed Won', 1, 0) as demo_closed,
    -- SHARED SECTION
    leads.lead_source as lead_source,
    leads.last_activity_date as lead_last_activity_date,
    opportunities.potential_to_close,
    opportunities.partner_stack_lead_key,
    opportunities.lead_source as opp_lead_source,
    accounts.source as account_source,
    coalesce(leads.lead_source, opportunities.lead_source, accounts.source) as shared_source,
    case
        when shared_source is null
            then 'empty'
        when (
            shared_source ilike any ('%inbound%', '%referral%')
            or shared_source in
            (
                'Inbound-Deel website',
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
                'LinkedIn/SN'
            )
        )
            then 'inbound'
        when (
            shared_source ilike '%outbound%'
            or shared_source in
            (
                'Outbound-Amplemarket',
                'Outbound-SDR',
                'Outbound SDR',
                'Outbound-AE',
                'Outbound-Chilipiper Demo Booking',
                'Outbound-Apollo',
                'Apollo',
                'Calendly - Direct Booking',
                'Outbound-Alliance'
            )
        )
            then 'outbound'
        else 'other'
    end as shared_source_group,
    case
        when
            least(
                coalesce(leads.first_demo_date, '2999-01-01'),
                coalesce(opportunities.first_demo_date, '2999-01-01')
            ) = '2999-01-01'
            then null
        else
            least(
                coalesce(leads.first_demo_date, '2999-01-01'),
                coalesce(opportunities.first_demo_date, '2999-01-01')
            )
    end as shared_first_demo_date,
    lower(
        coalesce(leads.partner_ref_code, opportunities.partner_ref_code, accounts.partner_ref_code)
    ) as shared_partner_ref_code,
    lower(leads.partner_ref_code) as partner_lead_source_ref_code,
    coalesce(opportunities.owner_id, leads.lead_owner, accounts.owner_id) as shared_owner_id,
    coalesce(
        opportunities.created_date, shared_first_demo_date, leads.lead_created_date
    ) as opp_created_or_demo_date,
    iff(
        (
            opportunities.opportunity_id is not null and (
                leads.is_converted = true or opportunities.is_sales_qualified = true
            )
        ),
        true,
        false
    ) as is_converted_or_sales_qualified,
    -- OPPORTUNITIES SECTION
    opportunities.opportunity_id,
    opportunities.created_date as opportunity_created_date,
    opportunities.owner_id as opportunity_owner_id,
    op_own.user_name as opportunity_owner_name,
    op_own.region as opportunity_owner_region,
    opportunities.sdr_owner as opportunity_sdr_owner,
    opportunities.opportunity_name,
    opportunities.stage_name,
    opportunities.stage_name_aggregated,
    opportunities.probability,
    opportunities.is_sales_qualified,
    opportunities.sales_qualified_date,
    opportunities.is_closed,
    opportunities.lead_source_details as opportunity_lead_source_details,
    opportunities.close_date,
    opportunities.is_won,
    opportunities.type,
    opportunities.fiscal,
    opportunities.loss_reason,
    opportunities.sub_loss_reason,
    opportunities.offered_platform,
    opportunities.closed_won_competitor_list,
    opportunities.closed_lost_competitor_list,
    opportunities.eor_pricing,
    opportunities.eor_partner,
    opportunities.expected_ftes,
    opportunities.contractor_pricing,
    opportunities.expected_contractors,
    opportunities.expected_shield,
    opportunities.partner_account_name,
    opportunities.ready_for_onboarding,
    opportunities.onboarding_start_date,
    opportunities.onboarding_completed_date,
    opportunities.client_first_payment_date,
    opportunities.amount,
    opportunities.last_activity_date as opportunity_last_activity_date,
    op_line_item.line_item_mrr_expected as total_sf_mrr_expected,
    op_line_item.hr_mrr_expected as total_hr_mrr_expected,
    op_line_item.mobility_mrr_expected as total_mobility_mrr_expected,
    op_line_item.opportunity_initial_mrr,
    op_line_item.has_ever_hr_product,
    op_line_item.has_mobility_product,
    -- OPPORTUNITY TEAM MEMBER SECTION
    coalesce(
        dim_part_mgr.opportunity_team_partnership_manager, pricebook.partnership_manager
    ) as opportunity_partnership_manager,
    coalesce(
        dim_part_mgr.opportunity_team_partnership_manager, pricebook.partnership_manager
    ) as true_partner_manager,
    opportunities.op_created_by_user_name,
    -- ACCOUNTS SECTION
    accounts.account_id,
    accounts.deel_organization_id,
    accounts.account_name,
    accounts.website,
    accounts.created_date as account_created_date,
    accounts.owner_id as account_owner_id,
    accounts.sdr_owner as account_sdr_owner,
    ssu_all.user_name as alliance_manager,
    ssa_all.account_name as alliance_account_name,
    accounts.csm_id,
    accounts.cs_customer_tier,
    accounts.experience_owner,
    accounts.account_type,
    bdr_users.user_name as bdr_account_owner,
    accounts.partner_subchannel,
    accounts.strategic_partner,
    accounts.is_reseller,
    accounts.partner_type,
    accounts.partner_channel,
    accounts.account_source_details,
    accounts.partner_priority,
    accounts.account_record_type,
    accounts.record_type_id,
    accounts.company_size_segment,
    accounts.company_segment,
    accounts.billing_country_code,
    accounts.industry as account_industry,
    accounts.specialities,
    accounts.initial_mrr,
    accounts.last_activity_date as account_last_activity_date,
    --ACCOUNT TEAM MEMBER SECTION
    ac_team_member.team_member_name as account_partnership_manager
from
    --dev_TRANSFORMATION.DBT_SALESFORCE.active_salesforce_accounts as a
    {{ ref('active_salesforce_accounts') }} as accounts
    --dev_TRANSFORMATION.DBT_SALESFORCE.active_salesforce_opportunities as o
    left join {{ ref('active_salesforce_opportunities') }} as opportunities
        on accounts.account_id = opportunities.account_id
    left join users as ssu_all
        on accounts.alliance_manager_id = ssu_all.user_id
    left join users as bdr_users
        on accounts.bdr_account_owner_id = bdr_users.user_id
    left join users as op_own
        on opportunities.owner_id = op_own.user_id
    left join {{ ref('active_salesforce_accounts') }} as ssa_all
        on accounts.alliance_source_account_id = ssa_all.account_id
    --TRANSFORMATION.DBT_SALESFORCE.active_salesforce_leads as l
    full outer join {{ ref('active_salesforce_leads') }} as leads
        on opportunities.opportunity_id = leads.opportunity_id
    left join otm as op_team_member
        on opportunities.opportunity_id = op_team_member.opportunity_id
    left join atm as ac_team_member
        on accounts.account_id = ac_team_member.account_id
    left join op_line_item
        on opportunities.opportunity_id = op_line_item.opportunity_id
    left join pricebook_partnership_manager as pricebook_part_man
        on
            accounts.partner_ref_code = pricebook_part_man.partner_ref_code
            and pricebook_part_man.account_record_type = 'Partner/Alliance'
    left join {{ ref('dim_partnerships_manager') }} as dim_part_mgr
        on accounts.account_id = dim_part_mgr.account_id
    left join {{ ref('dim_partnerships_manager') }} as pricebook
        on
            lower(
                coalesce(
                    leads.partner_ref_code, opportunities.partner_ref_code, accounts.partner_ref_code
                )
            ) = pricebook.partner_ref_code
            and pricebook.partner_ref_code is not null
            and pricebook.account_record_type = 'Partner/Alliance'
