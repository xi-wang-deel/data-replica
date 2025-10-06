-- int_eor_management_commissions.sql

{{ config(
    materialized = 'view',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with final as (

    select
        ec.eor_contract_id,
        case
            when ec.exclusivity_end > current_date() then 0 -- contract still free now
            when eor.profile_id in (48207, 43588) then 0.25 -- DR-2450
            when eor.profile_id in (35933, 47046) then 0.2 -- DR-3675
            when eor.profile_id in (35470) then 0.1 -- DR-3675
            when eor.is_affiliate = true then 1
            when eor.is_deel = true then 1
            when eor.original_eor_management_commission is not null then eor.original_eor_management_commission
            when eor.country in (
                'AM', 'AL', 'ZA', 'BR', 'NZ', 'HR', 'PL', 'DK', 'NO', 'LT', 'IN', 'TR', 'KE', 'NG', 'RO', 'RU', 'LV', 'MY', 'RS',
                'TN', 'UA', 'BY', 'AT', 'PA', 'UY', 'FI', 'CZ', 'CY', 'AQ', 'BG', 'SK', 'MA', 'BA', 'RW', 'KR', 'CR', 'CL', 'LK',
                'VN', 'HU'
            ) then 1
            when eor.country in ('ID', 'CN', 'PR') then 0.3
            when eor.country in ('CH') then 0.18
            when ec.exclusivity_end is not null
                then
                    case
                        when eor.country = 'AE' then 0.3
                        when eor.country in ('US', 'CA', 'DE', 'GB', 'IL') then 1
                        else 0
                    end
            when eor.country = 'AE' and eor.is_deel = false then 0.2
            when eor.country = 'AE' then 1
            else 0
        end as eor_management_commission,
        eor.pay_day
    from
        {{ ref('stg_deel_public__eor_contracts') }} as ec
        left join {{ ref('stg_deel_public_eor__eors') }} as eor
            on ec.eor_id = eor.eor_id

)

select *
from final
