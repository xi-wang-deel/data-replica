{{config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

select distinct
    a.id as account_id,
    a.deel_company_id_c as deel_organization_id, -- TODO IT NEEDS TO BE DEDUPED HERE
    a.name as account_name,
    a.created_date as created_date,
    a.owner_id as owner_id,
    a.sdr_owner_user_c as sdr_owner,
    a.user_c as csm_id,
    a.cs_customer_tier_c as cs_customer_tier,
    a.ex_owner_c as experience_owner,
    a.type as account_type, -- TO DISCUSS
    a.account_source as source, -- TO DISCUSS // 56% null
        case
            when a.company_size_c in ('Writing & Editing','Computer Games','Entertainment','Financial Services','Internet','Computer Software','Techmo') then ''
            when a.company_size_c = '0-1' then '1. Lower SMB: 1-50'
            when a.company_size_c in ('1-10','2-10') then '1. Lower SMB: 1-50'
            when a.company_size_c = '11-50' then '1. Lower SMB: 1-50'
            when a.company_size_c = '51-200' then '2. Upper SMB: 51-200'
            when a.company_size_c = '201-500' then '3. Lower MM: 201-500'
            when a.company_size_c = '501-1000' then '4. Upper MM: 501-2000'
            when a.company_size_c = '1001-5000' then '4. Upper MM: 501-2000'
            when a.company_size_c in ('5001-10000','5001-10,000','10,001+','1K+','10000+','31K+','10001+') then '4. Upper MM: 501-2000'
            when CAST(a.company_size_c as INT) >= 0 and CAST(a.company_size_c as INT) <=50 then '1. Lower SMB: 1-50'
            when CAST(a.company_size_c as INT) >= 51 and CAST(a.company_size_c as INT) <= 200 then '2. Upper SMB: 51-200'
            when CAST(a.company_size_c as INT) >= 201 and CAST(a.company_size_c as INT) <= 500 then '3. Lower MM: 201-500'
            when CAST(a.company_size_c as INT) >= 501 and CAST(a.company_size_c as INT) <= 2000 then '4. Upper MM: 501-2000'
            when CAST(a.company_size_c as INT) > 2000 then '5. Ent: 2000+'
            else 'N/A'
    end as company_size_segment,
    case
            when a.company_size_c in ('Writing & Editing','Computer Games','Entertainment','Financial Services','Internet','Computer Software','Techmo') then ''
            when a.company_size_c = '0-1' then 'SMB'
            when a.company_size_c in ('1-10','2-10') then 'SMB'
            when a.company_size_c = '11-50' then 'SMB'
            when a.company_size_c = '51-200' then 'SMB'
            when a.company_size_c = '201-500' then 'MM'
            when a.company_size_c = '501-1000' then 'MM'
            when a.company_size_c = '1001-5000' then 'MM'
            when a.company_size_c in ('5001-10000','5001-10,000','10,001+','1K+','10000+','31K+','10001+') then 'MM'
            when CAST(a.company_size_c as INT) >= 0 and CAST(a.company_size_c as INT) <=50 then 'SMB'
            when CAST(a.company_size_c as INT) >= 51 and CAST(a.company_size_c as INT) <= 200 then 'SMB'
            when CAST(a.company_size_c as INT) >= 201 and CAST(a.company_size_c as INT) <= 500 then 'SMB'
            when CAST(a.company_size_c as INT) >= 501 and CAST(a.company_size_c as INT) <= 2000 then 'MM'
            when CAST(a.company_size_c as INT) > 2000 then 'ENT'
            else 'N/A'
    end as company_segment,
    coalesce(ifcc.map_to, 'Unknown') as billing_country_code,
    a.industry as industry, -- TO DISCUSS
    a.specialties_c as specialities -- TO DISCUSS
--from RAW.SALESFORCE.ACCOUNT a
from {{source('salesforce','account')}} a
left join {{ref('input_for_clean_countries')}} ifcc
    on lower(ifcc.map_from) = lower(a.billing_country)
where
    a.is_deleted = false
order by
    created_date desc


