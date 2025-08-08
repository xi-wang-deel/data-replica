-- dim_deel_workers_tax_info.sql 

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

{%- set countries_tax_ids =
    [
        (('AL'), ('idNumber', 'PersonalIdNumber')),
        (('AR'), ('idNumber',)),
        (('AT'), ('socialInsuranceNumber',)),
        (('AZ'), ('socialSecurity',)),
        (('BA'), ('taxId',)),
        (('BG'), ('unifiedCivilNumber(Ucn)',)),
        (('KH'), ('idNumber',)),
        (('CN'), ('idNumber',)),
        (('CO'), ('idNumber',)),
        (('CR'), ('idNumber',)),
        (('CI'), ('CNPSNumber', 'idNumber')),
        (('CY'), ('taxId', 'socialInsuranceNumber')),
        (('CZ'), ('idNumber',)),
        (('EE'), ('idNumber',)),
        (('HK'), ('idNumber',)),
        (('JP'), ('idNumber',)),
        (('LT'), ('idNumber',)),
        (('MD'), ('idNumber',)),
        (('MK'), ('idNumber', 'EMBT')),
        (('PK'), ('idNumber',)),
        (('PE'), ('idNumber',)),
        (('RO'), ('idNumber',)),
        (('SK'), ('idNumber',)),
        (('KR'), ('idNumber',)),
        (('TH'), ('idNumber',)),
        (('TN'), ('CIN', 'socialSecurityNumber', 'idNumber')),
        (('TW'), ('taiwanIdNumber', 'idNumber')),
        (('TZ'), ('nationalIdentificationNumber', 'taxRefNumber')),
        (('ZA'), ('taxId','idNumber')),
        (('TR'), ('taxId','idNumber')),
        (('UA'), ('taxId',)),
        (('UY'), ('idNumber',)),
        (('UY'), ('idNumber',)),
        (('VN'), ('taxIdNumber', 'idNumber')),
        (('ZM'), ('f_TaxIDTPIN', 'f_SocialSecurityNumber')),
        (('SI'), ('taxCardNumber', 'idNumber')),
        (('RU'), ('taxId',)),
        (('RS'), ('taxId', 'idNumber')),
        (('PY'), ('PYLocalID','idNumber')),
        (('NA'), ('taxId', 'idNumber')),
        (('NG'), ('taxId', 'nin')),
        (('MA'), ('CNSS', 'idNumber')),
        (('MZ'), ('MZTaxpayerNumber', 'MZSocialSecurityNumber')),
        (('MU'), ('taxId', 'idNumber', 'nationalIdNumber')),
        (('MT'), ('socialSecurityNumber', 'whatIsYoursTaxCardNumber','idCardNumber', 'idNumber')),
        (('LV'), ('taxId', 'idNumber')),
        (('XK'), ('personalIdentificationNumber',)),
        (('KZ'), ('idNumber', 'individualIdentificationNumber')),
        (('HU'), ('taxId', 'TAJ')),
        (('IC'), ('taxIdNumber',)),
        (('ID'), ('kartuTandaPenduduk', 'taxId')),
        (('ET'), ('ETTaxIdentificationNumber',)),
        (('FI'), ('idNumber','finnishPersonalIdNumber')),
        (('HN'), ('taxNumber', 'idNumber')),
        (('GR'), ('taxNumber', 'socicalSecurityIdNumber', 'idNumber')),
        (('EG'), ('socialInsuranceNumber','idNumber',)),
        (('CL'), ('nationalIdentificationNumber',)),
        (('AU'), ('taxFileNumber', 'usiMemberNumber', 'smsfABN', 'smsfAccountNumber')),
        (('NO'), ('idNumber', 'passportNumber', 'dNumber')),
        (('FR'), ('ssin',)),
        (('BR'), ('CPF', 'idNumber','CTPS', 'PIS')),
        (('CA'), ('socialInsurance',)),
        (('DE'), ('insuranceNumber', 'taxId', 'vwlContractNumber', 'f_VisaNumber')),
        (('IN'), ('panCardNumber', 'idNumber', 'passportNumber', 'adharCardNumber', 'UANNumber')),
        (('IL'), ('National ID', 'idNumber')),
        (('ES'), ('socialSecurity', 'taxId', 'passportNumber', 'idNumber', 'spouseTaxId')),
        (('GB'), ('nationalInsuranceNumber','passportNumber')),
        (('US'), ('socialSecurity',)),
        (('IT'), ('taxId', 'f_VisaNumber')),
        (('DK'), ('cprSocialSecurityNumber', 'idNumber', 'passportNumber')),
        (('NL'), ('BSN','passportNumber')),
        (('CH'), ('ahvNumber',)),
        (('SE'), ('socialSecurityNumber', 'idNumber', 'passportNumber')),
        (('BE'), ('inszNumber', 'idNumber', 'nrn')),
        (('SG'), ('PESEL', 'identifyingNumber', 'idNumber', 'passportNumber')),
        (('HR'), ('OIB',)),
        (('IE'), ('PPSN',)),
        (('MY'), ('NRIC',)),
        (('MX'), ('RFC',)),
        (('NZ'), ('IRD',)),
        (('PH'), ('TIN',)),
        (('PL'), ('PESEL',)),
        (('LK'), ('taxIdNumber',)),
        (('PT'), ('socialSecurity', 'taxpayerNumber', 'idNumber', 'ptSpouseTaxID', 'ptChildrenTaxID'))
    ]
%}

with final as (
    select
        c.contract_oid as contract_id,
        case
            {%- for entry in countries_tax_ids %}
                {%- for doc in entry[1] %}
                    when
                        wi.contract_country_code = '{{ entry[0] }}'
                        and coalesce(
                            nullif(c.data['additionalInfo']['{{ doc }}']::text, ''), nullif(c2.data['additionalInfo']['{{ doc }}']::text, '')
                        ) is not null
                        then '{{ doc }}'
                {%- endfor %}
            {%- endfor %}
        end as tax_doc_name,

        case
            {%- for entry in countries_tax_ids %}
                when wi.contract_country_code = '{{ entry[0] }}'
                    then
                        {% if entry[1] | length == 1 %}
                            {% set doc = entry[1] | replace(',','') | replace ('(', '') | replace (')','') %}
                            coalesce(
                                case
                                    when
                                        c.data['additionalInfo'][{{ doc }}]::text = ''
                                        or contains(lower(c.data['additionalInfo'][{{ doc }}]::text), 'skipreason')
                                        then null
                                    else c.data['additionalInfo'][{{ doc }}]::text
                                end,
                                case
                                    when
                                        c2.data['additionalInfo'][{{ doc }}]::text = ''
                                        or contains(lower(c2.data['additionalInfo'][{{ doc }}]::text), 'skipreason')
                                        then null
                                    else c2.data['additionalInfo'][{{ doc }}]::text
                                end
                            )

                        {% else %}
                            coalesce(
                                {%- for doc in entry[1] %}
                                    case
                                        when
                                            c.data['additionalInfo']['{{ doc }}']::text = ''
                                            or contains(lower(c.data['additionalInfo']['{{ doc }}']::text), 'skipreason')
                                            then null
                                        else c.data['additionalInfo']['{{ doc }}']::text
                                    end,
                                    case
                                        when
                                            c2.data['additionalInfo']['{{ doc }}']::text = ''
                                            or contains(lower(c2.data['additionalInfo']['{{ doc }}']::text), 'skipreason')
                                            then null
                                        else c2.data['additionalInfo']['{{ doc }}']::text
                                    end

                                    {% if not loop.last %} , 
                                    {%- endif %} 
                                {%- endfor %}
                            )
                        {% endif %}
            {%- endfor %}

        end as tax_doc_number
    from {{ ref('stg_deel_public__contract') }} as c
        inner join {{ source('ddd_people', 'dim_workers_source') }} as wi
            on c.contract_oid = wi.contract_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('stg_deel_public__contract') }} as c2
            on ec.employee_contract_id = c2.contract_id
    where wi.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'

)

select *
from final
