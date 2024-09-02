{{ config(
    schema = 'salesforce',
    tags= ['salesforce'],
    enabled = false
  ) }}


select
    a.id as account_id,
    a.deel_company_id_c as deel_organization_id, -- TODO IT NEEDS TO BE DEDUPED HERE
    a.name as account_name,
    a.website,
    a.created_date as created_date,
    iff(a.owner_id = '0056Q000007YfVzQAK', '0056Q000007YgC0QAK', a.owner_id) as owner_id,
    a.sdr_owner_user_c as sdr_owner,
    a.main_poc_c as main_poc_id,
    a.user_c as csm_id,
    a.bdr_account_owner_c as bdr_account_owner_id,
    a.onboarding_manager_account_owner_c as sf_onboarding_manager_id, -- OBM field CS
    a.vitally_onboarding_status_c as sf_onboarding_status,
    a.onboarding_status_hr_c as deel_hr_onboarding_status,
    a.stage_c as sf_stage,
    iff(a.account_source_detail_c is null, 'not-set', a.account_source_detail_c) as account_source_details,
    a.vitally_target_first_payment_date_c as target_first_payment_date,
    a.cs_customer_tier_c as cs_customer_tier,
    a.csm_region_c as csm_region,
    a.client_segment_c as account_csm_segment, -- this is a segmenting specific to cs team
    a.main_poc_territory_c as main_poc_territory,
    a.ex_owner_c as experience_owner,
    a.type as account_type,
    a.partner_priority_c as partner_priority,
    a.account_source as source, -- TO DISCUSS // 56% null
    a.partner_lead_source_c as partner_ref_code,
    a.partner_channel_c_c as partner_channel,
    a.partner_type_c_c as partner_type,
    a.partner_sub_channel_c as partner_subchannel,
    a.strategic_partner_c as strategic_partner,
    a.is_reseller_c as is_reseller,
    a.record_type_id as record_type_id,
    rt.name as account_record_type,
    a.team_size_segment_c as company_size,
    case
        when a.team_size_segment_c in ('1-50', '51-200') then 'SMB'
        when a.team_size_segment_c = '201-2000' then 'MM'
        when a.team_size_segment_c = '2000+' then 'ENT'
    end as company_segment,
    case
        when a.team_size_segment_c = '1-50' then '1. Lower SMB: 1-50'
        when a.team_size_segment_c = '51-200' then '2. Upper SMB: 51-200'
        when a.team_size_segment_c = '201-2000' then '3. MM: 201-2000'
        when a.team_size_segment_c = '2000+' then '4. Ent: 2000+'
    end as company_size_segment,

    coalesce(ifcc.map_to, 'Unknown') as billing_country_code,
    a.industry as industry, -- TO DISCUSS
    a.specialties_c as specialities, -- TO DISCUSS
    a.alliance_manager_c as alliance_manager_id,
    a.alliance_account_source_c as alliance_source_account_id,
    a.initial_mrr_c as initial_mrr,
    a.last_activity_date
from {{ source('salesforce', 'account') }} as a
    left join {{ ref('input_for_clean_countries') }} as ifcc
        on lower(ifcc.map_from) = lower(a.billing_country)
    left join {{ ref('sf_record_type') }} as rt
        on rt.record_type_id = a.record_type_id
        and rt.is_active

where a.is_deleted = false
