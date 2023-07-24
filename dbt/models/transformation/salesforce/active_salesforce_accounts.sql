{{ config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  }) }}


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
    a.is_reseller_c as is_reseller,
    a.record_type_id as record_type_id,
    rt.name as account_record_type,
    coalesce(a.company_size_c::text, a.company_size_number_c::text,a.team_size_segment_c::text) as company_size,
    case
        when replace(company_size, ' ', '') in ('0-1', '1-1', '1-10', '1to10', '2-10', '1-50', '10-15', '1-15', 'SMB', '10 - 19', '10 to 50', '2-10 employees', '0-10', '10 - 50', '0 - 9', '20 - 49', '0-50', '20 - 49', '0 - 9', '10 - 19') then '1. Lower SMB: 1-50'
        when replace(company_size, ' ', '') in ('11-50', '11to50', '21-50') then '1. Lower SMB: 1-50'
        when replace(company_size, ' ', '') in ('51-200', '51to200', '50-100', '51-200employess', '50-200', '100-200', '101-250', '51-100', '50-201', '50 to 100', '51-200 employees', '50 - 99') then '2. Upper SMB: 51-200'
        when replace(company_size, ' ', '') in ('201-500', '201to500', '200-500', '200+', '251-500', '200-500', '201+', 'Medium(200-499Employees)', 'MM', '300 Employees', '250 to 500', '250 - 499', '201-500 employees', '250 - 499') then '3. Lower MM: 201-500'
        when replace(company_size, ' ', '') in ('501-1000', '500-1000', '501-1,000', '501to1000', '201-1000', '500+', '200-1000', '>850', '500-700') then '4. Upper MM: 501-2000'
        when replace(company_size, ' ', '') in ('1001-5000', '1,001-5,000employees', '1,001-5,000', '1001to5000', '1001+', '1000+', '201-2000', '200-2000', '501-2000', '600 - 1000', '1000-2000', '500 to 1,000', '500 - 999') then '4. Upper MM: 501-2000'
        when replace(company_size, ' ', '') in ('5001-10000', '5001-1000', '5,001-10,000', '5001to10000', '5001-10,000', '10,001+', '1K+', '10000+', '31K+', '10001+', '10001to100000000',
                                 '16K+', '7.5K+', 'Enterprise', '2,000-5,000', '8.5K+', '58K+', '44K+', '34K+', '2000+', '5,001-10,001+', '10,000 to 25,000', '2,500 to 5,000', '5,000 - 9,999', '5,000 to 10,000', '5000-10000', '10,001+ employees') then '5. Ent: 2000+'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) between 0 and 50 then '1. Lower SMB: 1-50'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) between 51 and 200 then '2. Upper SMB: 51-200'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) between 201 and 500 then '3. Lower MM: 201-500'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) between 501 and 2000 then '4. Upper MM: 501-2000'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) > 2000 then '5. Ent: 2000+'
        else 'N/A'
    end as company_size_segment,
    case
        when replace(company_size, ' ', '') in ('0-1', '1-1', '1-10', '1to10', '2-10', '1-50', '10-15', '1-15', 'SMB') then 'SMB'
        when replace(company_size, ' ', '') in ('11-50', '11to50', '21-50') then 'SMB'
        when replace(company_size, ' ', '') in ('51-200', '51to200', '50-100', '51-200employess', '50-200', '100-200', '101-250', '51-100') then 'SMB'
        when replace(company_size, ' ', '') in ('201-500', '201to500', '200-500', '251-500', '200-500', 'Medium(200-499Employees)', 'MM') then 'MM'
        when replace(company_size, ' ', '') in ('501-1000', '500-1000', '501-1,000', '501to1000', '201-1000', '200-1000', '>850') then 'MM'
        when replace(company_size, ' ', '') in ('1001-5000', '1,001-5,000employees', '1,001-5,000', '1001to5000', '201-2000', '200-2000') then 'MM'
        when replace(company_size, ' ', '') in ('5001-10000', '5001-1000', '5,001-10,000', '5001to10000', '5001-10,000', '10,001+', '1K+', '10000+', '31K+', '10001+', '10001to100000000',
                                 '16K+', '7.5K+', 'Enterprise', '2,000-5,000', '8.5K+', '58K+', '44K+', '34K+') then 'ENT'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) between 0 and 50 then 'SMB'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) between 51 and 200 then 'SMB'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) between 201 and 500 then 'MM'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) between 501 and 2000 then 'MM'
        when try_cast(replace(replace(company_size, '+', ''), ',', '') as int) > 2000 then 'ENT'
        else 'N/A'
    end as company_segment,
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
