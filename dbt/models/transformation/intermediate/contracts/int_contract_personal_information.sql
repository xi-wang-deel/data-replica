-- int_contract_personal_information

{{
  config(
    materialized = 'view',
    schema = 'contracts',
    tags = ['daily']
  )
}}

select
    coalesce(eor_contract.contract_id, c.contract_id) as contract_id,
    c.contract_id as employee_contract_id,
    us_employee_profile.profile_id as employee_id,
    es.employee_personal_id as employee_personal_id,
    c.contract_oid as employee_oid,
    IFF(eor_contract.contract_id is not null, 'eor', c.contract_type) as contract_type,
    es.employee_legal_name as full_employee_legal_name,
    us_employee_profile.first_name as first_name,
    us_employee_profile.last_name as last_name,
    int_c.worker_email as employee_email,
    c.gender as gender,
    case
        when lower(c.gender) in ('man', 'hombre', 'masculino', 'm', 'male', 'boy') then 'male'
        when lower(c.gender) in ('female', 'f', 'woman', 'girl') then 'female'
        when lower(c.gender) in ('intersex', 'non-binary', 'diverse', 'other', 'genderqueer', 'genderfluid', 'x') then 'other'
        when lower(c.gender) in ('undisclosed', 'prefer not to disclose', 'i prefer not to say', 'prefer not to say') then 'undisclosed'
        else 'unknown'
    end as gender_clean,
    c.data:additionalInfo:socialSecurity::text as ssn,
    c.data:additionalInfo:nameChinese::text as name_chinese,
    c.data:additionalInfo:passportNumber::text as passport_number,
    TRY_TO_DATE(c.data:additionalInfo:passportValidateDate::text) as passport_validity_date,
    us_employee_profile.email as email,
    es.employee_address as employee_address,
    coalesce(
        hp_address.street,
        p_address.street,
        us_employee_profile.company_data:street
    ) as street,
    coalesce(hp_address.city, p_address.city, us_employee_profile.company_data:city) as city,
    coalesce(hp_address.state, p_address.state, us_employee_profile.company_data['state'], us_employee_profile.company_data['province']) as state,
    coalesce(hp_address.country, p_address.country, us_employee_profile.company_data:country) as country,
    coalesce(hp_address.zip, p_address.zip, us_employee_profile.company_data:zip) as zip,
    TRY_TO_DATE(
        coalesce(
            nullif(employee_contract_additional_info.dob, ''),
            hris_p.date_of_birth::text,
            us_employee_profile.birth_date::text,
            nullif(us_employee_profile.company_data:personal:birthDate, ''),
            nullif(c.data:additionalInfo:dob, '')

        )
    ) as dob,
    c.data:additionalInfo:maritalStatus as marital_status,
    es.employee_nationality as nationality,
    coalesce(
        nullif(trim(concat(hp_address.calling_code, hp_address.phone)), ''),
        nullif(trim(concat(p_address.calling_code, p_address.phone)), ''),
        case
            when us_employee_profile.company_data:phone:code is not null and us_employee_profile.company_data:phone:number is not null
                then concat(us_employee_profile.company_data:phone:code, ' ', us_employee_profile.company_data:phone:number)
            else us_employee_profile.company_data:phone:number
        end,
        us_employee_profile.company_data:phone,
        us_employee_profile.company_data:personal:phone,
        c.data:additionalInfo:phoneNumber,
        employee_contract_additional_info.phone_number
    ) as phone_number,
    us_employee_employment_active_term.job_title as job_title,
    COALESCE(es.salary, us_employee_employment_active_term.rate) as salary,
    COALESCE(es.currency, us_employee_employment_active_term.pay_currency) as salary_currency,
    coalesce(eor_contract.start_date, es.late_start_date, c.effective_date) as employment_start_date,
    coalesce(tf.end_date, es.end_date, c.completion_date) as employment_end_date,
    us_employee_bank_info.status as bank_information_status,
    c.data:additionalInfo:idNumber::text as id_number,
    TRY_TO_DATE(c.data:additionalInfo:idValidateDate::text) as id_validity_date,
    us_employee_bank_info.data['fullName']::text as bank_information_full_name,
    es.eor_employee_signature as sow_eor_employee_signature,
    es.client_signature as sow_client_signature,
    es.actioner_email as sow_actioner_email,
    es.eor_client_signature as sow_eor_client_signature,
    es.requester_name as sow_requester_name,
    es.requester_email as sow_requester_email,

    -- I9 1 details
    i9_1.apartment as i9_sections_1_apartment,
    i9_1.dob as i9_sections_1_dob,
    i9_1.street as i9_sections_1_street,
    i9_1.preparer_or_translator_last_name as i9_sections_1_preparer_or_translator_last_name,
    i9_1.preparer_or_translator_first_name as i9_sections_1_preparer_or_translator_first_name,
    i9_1.passport_number as i9_sections_1_passport_number,
    i9_1.middle_name as i9_sections_1_middle_name,
    i9_1.first_name as i9_sections_1_first_name,
    i9_1.last_name as i9_sections_1_last_name,
    i9_1.other_last_name as i9_sections_1_other_last_name,
    i9_1.email as i9_sections_1_email,
    i9_1.signature as i9_sections_1_signature,
    i9_1.preparer_or_translator_address as i9_sections_1_preparer_or_translator_address,
    i9_1.arn_uscis_number as i9_sections_1_arn_uscis_number,
    i9_1.us_ssn as i9_sections_1_us_ssn,
    i9_1.phone as i9_sections_1_phone,
    i9_1.i94_number as i9_sections_1_i94_number,
    i9_1.preparer_or_translator_zip as i9_sections_1_preparer_or_translator_zip,

    -- I9 2 details
    i9_2.representative_first_name as i9_sections_2_representative_first_name,
    i9_2.representative_last_name as i9_sections_2_representative_last_name,
    i9_2.employee_first_name as i9_sections_2_employee_first_name,
    i9_2.employee_middle_name as i9_sections_2_employee_middle_name,
    i9_2.employee_last_name as i9_sections_2_employee_last_name,
    i9_2.representative_zip as i9_sections_2_representative_zip,

    c.invited_contractor_email as onboarding_invited_employee_email,
    onb.cancellation_actioner_email as onboarding_cancellation_actioner_email,


    case
        when nullif(us_employee_bank_info.data['A/C']::text, '') is not null then 'A/C'
        when nullif(us_employee_bank_info.data['Account numbe']::text, '') is not null then 'Account numbe'
        when nullif(us_employee_bank_info.data['Account number']::text, '') is not null then 'Account number'
        when nullif(us_employee_bank_info.data['Account Number']::text, '') is not null then 'Account Number'
        when nullif(us_employee_bank_info.data['account number']::text, '') is not null then 'account number'
        when nullif(us_employee_bank_info.data['account_number']::text, '') is not null then 'account_number'
        when nullif(us_employee_bank_info.data['accountNumber']::text, '') is not null then 'accountNumber'
        when nullif(us_employee_bank_info.data['AccountNumber']::text, '') is not null then 'AccountNumber'
        when nullif(us_employee_bank_info.data['accountNumberPhpAccountsOnly']::text, '') is not null then 'accountNumberPhpAccountsOnly'
        when nullif(us_employee_bank_info.data['accountNumberRib']::text, '') is not null then 'accountNumberRib'
        when nullif(us_employee_bank_info.data['bank account']::text, '') is not null then 'bank account'
        when nullif(us_employee_bank_info.data['bank account number']::text, '') is not null then 'bank account number'
        when nullif(us_employee_bank_info.data['bank_account']::text, '') is not null then 'bank_account'
        when nullif(us_employee_bank_info.data['bankAccount']::text, '') is not null then 'bankAccount'
        when nullif(us_employee_bank_info.data['bankaccountNumber']::text, '') is not null then 'bankaccountNumber'
        when nullif(us_employee_bank_info.data['bankAccountNumber']::text, '') is not null then 'bankAccountNumber'
        when nullif(us_employee_bank_info.data['bsb']::text, '') is not null then 'bsb'
        when nullif(us_employee_bank_info.data['BSB']::text, '') is not null then 'BSB'
        when nullif(us_employee_bank_info.data['bsbCode']::text, '') is not null then 'bsbCode'
        when nullif(us_employee_bank_info.data['clabe']::text, '') is not null then 'clabe'
        when nullif(us_employee_bank_info.data['Clabe']::text, '') is not null then 'Clabe'
        when nullif(us_employee_bank_info.data['CLABE']::text, '') is not null then 'CLABE'
        when nullif(us_employee_bank_info.data['CPF']::text, '') is not null then 'CPF'
        when nullif(us_employee_bank_info.data['cpfCnpj']::text, '') is not null then 'cpfCnpj'
        when nullif(us_employee_bank_info.data['Elektronisk IBAN-kontonummer']::text, '') is not null then 'Elektronisk IBAN-kontonummer'
        when nullif(us_employee_bank_info.data['iban']::text, '') is not null then 'iban'
        when nullif(us_employee_bank_info.data['Iban']::text, '') is not null then 'Iban'
        when nullif(us_employee_bank_info.data['IBAN']::text, '') is not null then 'IBAN'
        when nullif(us_employee_bank_info.data['ibanAccountNumber']::text, '') is not null then 'ibanAccountNumber'
        when nullif(us_employee_bank_info.data['Norwegian account number']::text, '') is not null then 'Norwegian account number'
        when nullif(us_employee_bank_info.data['Numer IBAN BNP Paribas:']::text, '') is not null then 'Numer IBAN BNP Paribas:'
        when nullif(us_employee_bank_info.data['Papirformatert IBAN-kontonummer:']::text, '') is not null then 'Papirformatert IBAN-kontonummer:'
        when nullif(us_employee_bank_info.data['recipientsIban']::text, '') is not null then 'recipientsIban'
    end as bank_information_account_number_type,

    case
        when nullif(us_employee_bank_info.data['A/C']::text, '') is not null then us_employee_bank_info.data['A/C']::text
        when nullif(us_employee_bank_info.data['Account numbe']::text, '') is not null then us_employee_bank_info.data['Account numbe']::text
        when nullif(us_employee_bank_info.data['Account number']::text, '') is not null then us_employee_bank_info.data['Account number']::text
        when nullif(us_employee_bank_info.data['Account Number']::text, '') is not null then us_employee_bank_info.data['Account Number']::text
        when nullif(us_employee_bank_info.data['account number']::text, '') is not null then us_employee_bank_info.data['account number']::text
        when nullif(us_employee_bank_info.data['account_number']::text, '') is not null then us_employee_bank_info.data['account_number']::text
        when nullif(us_employee_bank_info.data['accountNumber']::text, '') is not null then us_employee_bank_info.data['accountNumber']::text
        when nullif(us_employee_bank_info.data['AccountNumber']::text, '') is not null then us_employee_bank_info.data['AccountNumber']::text
        when
            nullif(us_employee_bank_info.data['accountNumberPhpAccountsOnly']::text, '') is not null
            then us_employee_bank_info.data['accountNumberPhpAccountsOnly']::text
        when nullif(us_employee_bank_info.data['accountNumberRib']::text, '') is not null then us_employee_bank_info.data['accountNumberRib']::text
        when nullif(us_employee_bank_info.data['bank account']::text, '') is not null then us_employee_bank_info.data['bank account']::text
        when nullif(us_employee_bank_info.data['bank account number']::text, '') is not null then us_employee_bank_info.data['bank account number']::text
        when nullif(us_employee_bank_info.data['bank_account']::text, '') is not null then us_employee_bank_info.data['bank_account']::text
        when nullif(us_employee_bank_info.data['bankAccount']::text, '') is not null then us_employee_bank_info.data['bankAccount']::text
        when nullif(us_employee_bank_info.data['bankaccountNumber']::text, '') is not null then us_employee_bank_info.data['bankaccountNumber']::text
        when nullif(us_employee_bank_info.data['bankAccountNumber']::text, '') is not null then us_employee_bank_info.data['bankAccountNumber']::text
        when nullif(us_employee_bank_info.data['bsb']::text, '') is not null then us_employee_bank_info.data['bsb']::text
        when nullif(us_employee_bank_info.data['BSB']::text, '') is not null then us_employee_bank_info.data['BSB']::text
        when nullif(us_employee_bank_info.data['bsbCode']::text, '') is not null then us_employee_bank_info.data['bsbCode']::text
        when nullif(us_employee_bank_info.data['clabe']::text, '') is not null then us_employee_bank_info.data['clabe']::text
        when nullif(us_employee_bank_info.data['Clabe']::text, '') is not null then us_employee_bank_info.data['Clabe']::text
        when nullif(us_employee_bank_info.data['CLABE']::text, '') is not null then us_employee_bank_info.data['CLABE']::text
        when nullif(us_employee_bank_info.data['CPF']::text, '') is not null then us_employee_bank_info.data['CPF']::text
        when nullif(us_employee_bank_info.data['cpfCnpj']::text, '') is not null then us_employee_bank_info.data['cpfCnpj']::text
        when
            nullif(us_employee_bank_info.data['Elektronisk IBAN-kontonummer']::text, '') is not null
            then us_employee_bank_info.data['Elektronisk IBAN-kontonummer']::text
        when nullif(us_employee_bank_info.data['iban']::text, '') is not null then us_employee_bank_info.data['iban']::text
        when nullif(us_employee_bank_info.data['Iban']::text, '') is not null then us_employee_bank_info.data['Iban']::text
        when nullif(us_employee_bank_info.data['IBAN']::text, '') is not null then us_employee_bank_info.data['IBAN']::text
        when nullif(us_employee_bank_info.data['ibanAccountNumber']::text, '') is not null then us_employee_bank_info.data['ibanAccountNumber']::text
        when
            nullif(us_employee_bank_info.data['Norwegian account number']::text, '') is not null
            then us_employee_bank_info.data['Norwegian account number']::text
        when nullif(us_employee_bank_info.data['Numer IBAN BNP Paribas:']::text, '') is not null then us_employee_bank_info.data['Numer IBAN BNP Paribas:']::text
        when
            nullif(us_employee_bank_info.data['Papirformatert IBAN-kontonummer:']::text, '') is not null
            then us_employee_bank_info.data['Papirformatert IBAN-kontonummer:']::text
        when nullif(us_employee_bank_info.data['recipientsIban']::text, '') is not null then us_employee_bank_info.data['recipientsIban']::text
    end as bank_information_account_number,

    case
        when nullif(us_employee_bank_info.data['abartn']::text, '') is not null then 'abartn'
        when nullif(us_employee_bank_info.data['ACH']::text, '') is not null then 'ACH'
        when nullif(us_employee_bank_info.data['achRoutingNumber']::text, '') is not null then 'achRoutingNumber'
        when nullif(us_employee_bank_info.data['ACHRoutingNumber']::text, '') is not null then 'ACHRoutingNumber'
        when nullif(us_employee_bank_info.data['Bank code Bic Swift:']::text, '') is not null then 'Bank code Bic Swift:'
        when nullif(us_employee_bank_info.data['bankCodeBicSwift']::text, '') is not null then 'bankCodeBicSwift'
        when nullif(us_employee_bank_info.data['bankRoutingNumber']::text, '') is not null then 'bankRoutingNumber'
        when nullif(us_employee_bank_info.data['bic']::text, '') is not null then 'bic'
        when nullif(us_employee_bank_info.data['Bic']::text, '') is not null then 'Bic'
        when nullif(us_employee_bank_info.data['BIC']::text, '') is not null then 'BIC'
        when nullif(us_employee_bank_info.data['Bic/Swift']::text, '') is not null then 'Bic/Swift'
        when nullif(us_employee_bank_info.data['BicSwiftCode']::text, '') is not null then 'BicSwiftCode'
        when nullif(us_employee_bank_info.data['clearingNumber']::text, '') is not null then 'clearingNumber'
        when nullif(us_employee_bank_info.data['cnapsCode']::text, '') is not null then 'cnapsCode'
        when nullif(us_employee_bank_info.data['recipientsBankNameBicSwift']::text, '') is not null then 'recipientsBankNameBicSwift'
        when nullif(us_employee_bank_info.data['routing']::text, '') is not null then 'routing'
        when nullif(us_employee_bank_info.data['Routing No']::text, '') is not null then 'Routing No'
        when nullif(us_employee_bank_info.data['RoutingNumber']::text, '') is not null then 'RoutingNumber'
        when nullif(us_employee_bank_info.data['sort']::text, '') is not null then 'sort'
        when nullif(us_employee_bank_info.data['sortCode']::text, '') is not null then 'sortCode'
        when nullif(us_employee_bank_info.data['SortCode']::text, '') is not null then 'SortCode'
        when nullif(us_employee_bank_info.data['swift']::text, '') is not null then 'swift'
        when nullif(us_employee_bank_info.data['Swift']::text, '') is not null then 'Swift'
        when nullif(us_employee_bank_info.data['SWIFT']::text, '') is not null then 'SWIFT'
        when nullif(us_employee_bank_info.data['Swift:Bic']::text, '') is not null then 'Swift:Bic'
        when nullif(us_employee_bank_info.data['SWIFT/BIC BNP Paribas']::text, '') is not null then 'SWIFT/BIC BNP Paribas'
        when nullif(us_employee_bank_info.data['swiftBic']::text, '') is not null then 'swiftBic'
        when nullif(us_employee_bank_info.data['swiftBicCode']::text, '') is not null then 'swiftBicCode'
        when nullif(us_employee_bank_info.data['swiftBICCode']::text, '') is not null then 'swiftBICCode'
        when nullif(us_employee_bank_info.data['swiftCode']::text, '') is not null then 'swiftCode'
        when nullif(us_employee_bank_info.data['transit']::text, '') is not null then 'transit'
        when nullif(us_employee_bank_info.data['transit Number']::text, '') is not null then 'transit Number'
        when nullif(us_employee_bank_info.data['transitNumber']::text, '') is not null then 'transitNumber'
        when nullif(us_employee_bank_info.data['Uk Sort Code']::text, '') is not null then 'Uk Sort Code'
        when nullif(us_employee_bank_info.data['ukSortCode']::text, '') is not null then 'ukSortCode'
    end as bank_information_bank_code_1_type,

    case
        when nullif(us_employee_bank_info.data['abartn']::text, '') is not null then us_employee_bank_info.data['abartn']::text
        when nullif(us_employee_bank_info.data['ACH']::text, '') is not null then us_employee_bank_info.data['ACH']::text
        when nullif(us_employee_bank_info.data['achRoutingNumber']::text, '') is not null then us_employee_bank_info.data['achRoutingNumber']::text
        when nullif(us_employee_bank_info.data['ACHRoutingNumber']::text, '') is not null then us_employee_bank_info.data['ACHRoutingNumber']::text
        when nullif(us_employee_bank_info.data['Bank code Bic Swift:']::text, '') is not null then us_employee_bank_info.data['Bank code Bic Swift:']::text
        when nullif(us_employee_bank_info.data['bankCodeBicSwift']::text, '') is not null then us_employee_bank_info.data['bankCodeBicSwift']::text
        when nullif(us_employee_bank_info.data['bankRoutingNumber']::text, '') is not null then us_employee_bank_info.data['bankRoutingNumber']::text
        when nullif(us_employee_bank_info.data['bic']::text, '') is not null then us_employee_bank_info.data['bic']::text
        when nullif(us_employee_bank_info.data['Bic']::text, '') is not null then us_employee_bank_info.data['Bic']::text
        when nullif(us_employee_bank_info.data['BIC']::text, '') is not null then us_employee_bank_info.data['BIC']::text
        when nullif(us_employee_bank_info.data['Bic/Swift']::text, '') is not null then us_employee_bank_info.data['Bic/Swift']::text
        when nullif(us_employee_bank_info.data['BicSwiftCode']::text, '') is not null then us_employee_bank_info.data['BicSwiftCode']::text
        when nullif(us_employee_bank_info.data['clearingNumber']::text, '') is not null then us_employee_bank_info.data['clearingNumber']::text
        when nullif(us_employee_bank_info.data['cnapsCode']::text, '') is not null then us_employee_bank_info.data['cnapsCode']::text
        when
            nullif(us_employee_bank_info.data['recipientsBankNameBicSwift']::text, '') is not null
            then us_employee_bank_info.data['recipientsBankNameBicSwift']::text
        when nullif(us_employee_bank_info.data['routing']::text, '') is not null then us_employee_bank_info.data['routing']::text
        when nullif(us_employee_bank_info.data['Routing No']::text, '') is not null then us_employee_bank_info.data['Routing No']::text
        when nullif(us_employee_bank_info.data['RoutingNumber']::text, '') is not null then us_employee_bank_info.data['RoutingNumber']::text
        when nullif(us_employee_bank_info.data['sort']::text, '') is not null then us_employee_bank_info.data['sort']::text
        when nullif(us_employee_bank_info.data['sortCode']::text, '') is not null then us_employee_bank_info.data['sortCode']::text
        when nullif(us_employee_bank_info.data['SortCode']::text, '') is not null then us_employee_bank_info.data['SortCode']::text
        when nullif(us_employee_bank_info.data['swift']::text, '') is not null then us_employee_bank_info.data['swift']::text
        when nullif(us_employee_bank_info.data['Swift']::text, '') is not null then us_employee_bank_info.data['Swift']::text
        when nullif(us_employee_bank_info.data['SWIFT']::text, '') is not null then us_employee_bank_info.data['SWIFT']::text
        when nullif(us_employee_bank_info.data['Swift:Bic']::text, '') is not null then us_employee_bank_info.data['Swift:Bic']::text
        when nullif(us_employee_bank_info.data['SWIFT/BIC BNP Paribas']::text, '') is not null then us_employee_bank_info.data['SWIFT/BIC BNP Paribas']::text
        when nullif(us_employee_bank_info.data['swiftBic']::text, '') is not null then us_employee_bank_info.data['swiftBic']::text
        when nullif(us_employee_bank_info.data['swiftBicCode']::text, '') is not null then us_employee_bank_info.data['swiftBicCode']::text
        when nullif(us_employee_bank_info.data['swiftBICCode']::text, '') is not null then us_employee_bank_info.data['swiftBICCode']::text
        when nullif(us_employee_bank_info.data['swiftCode']::text, '') is not null then us_employee_bank_info.data['swiftCode']::text
        when nullif(us_employee_bank_info.data['transit']::text, '') is not null then us_employee_bank_info.data['transit']::text
        when nullif(us_employee_bank_info.data['transit Number']::text, '') is not null then us_employee_bank_info.data['transit Number']::text
        when nullif(us_employee_bank_info.data['transitNumber']::text, '') is not null then us_employee_bank_info.data['transitNumber']::text
        when nullif(us_employee_bank_info.data['Uk Sort Code']::text, '') is not null then us_employee_bank_info.data['Uk Sort Code']::text
        when nullif(us_employee_bank_info.data['ukSortCode']::text, '') is not null then us_employee_bank_info.data['ukSortCode']::text
    end as bank_information_bank_code_1,

    case
        when nullif(us_employee_bank_info.data['accountPrefixOptional']::text, '') is not null then 'accountPrefixOptional'
        when nullif(us_employee_bank_info.data['bank_code']::text, '') is not null then 'bank_code'
        when nullif(us_employee_bank_info.data['bankBranchcode']::text, '') is not null then 'bankBranchcode'
        when nullif(us_employee_bank_info.data['bankBranchCode']::text, '') is not null then 'bankBranchCode'
        when nullif(us_employee_bank_info.data['bankcode']::text, '') is not null then 'bankcode'
        when nullif(us_employee_bank_info.data['bankCode']::text, '') is not null then 'bankCode'
        when nullif(us_employee_bank_info.data['BankCode']::text, '') is not null then 'BankCode'
        when nullif(us_employee_bank_info.data['bankInstitutionNumber']::text, '') is not null then 'bankInstitutionNumber'
        when nullif(us_employee_bank_info.data['Branch number']::text, '') is not null then 'Branch number'
        when nullif(us_employee_bank_info.data['branchCode']::text, '') is not null then 'branchCode'
        when nullif(us_employee_bank_info.data['BranchCode']::text, '') is not null then 'BranchCode'
        when nullif(us_employee_bank_info.data['branchNumber']::text, '') is not null then 'branchNumber'
        when nullif(us_employee_bank_info.data['BranchNumber']::text, '') is not null then 'BranchNumber'
        when nullif(us_employee_bank_info.data['branchTransitNumber']::text, '') is not null then 'branchTransitNumber'
        when nullif(us_employee_bank_info.data['Ifsc']::text, '') is not null then 'Ifsc'
        when nullif(us_employee_bank_info.data['IFSC']::text, '') is not null then 'IFSC'
        when nullif(us_employee_bank_info.data['ifscBankBranch']::text, '') is not null then 'ifscBankBranch'
        when nullif(us_employee_bank_info.data['ifscCode']::text, '') is not null then 'ifscCode'
        when nullif(us_employee_bank_info.data['iin']::text, '') is not null then 'iin'
        when nullif(us_employee_bank_info.data['instituionNumber']::text, '') is not null then 'instituionNumber'
        when nullif(us_employee_bank_info.data['institution Number']::text, '') is not null then 'institution Number'
        when nullif(us_employee_bank_info.data['institutionNumber']::text, '') is not null then 'institutionNumber'
        when nullif(us_employee_bank_info.data['prefix']::text, '') is not null then 'prefix'
        when nullif(us_employee_bank_info.data['Rib Key']::text, '') is not null then 'Rib Key'
        when nullif(us_employee_bank_info.data['RIBKey']::text, '') is not null then 'RIBKey'
    end as bank_information_bank_code_2_type,

    case
        when nullif(us_employee_bank_info.data['accountPrefixOptional']::text, '') is not null then us_employee_bank_info.data['accountPrefixOptional']::text
        when nullif(us_employee_bank_info.data['bank_code']::text, '') is not null then us_employee_bank_info.data['bank_code']::text
        when nullif(us_employee_bank_info.data['bankBranchcode']::text, '') is not null then us_employee_bank_info.data['bankBranchcode']::text
        when nullif(us_employee_bank_info.data['bankBranchCode']::text, '') is not null then us_employee_bank_info.data['bankBranchCode']::text
        when nullif(us_employee_bank_info.data['bankcode']::text, '') is not null then us_employee_bank_info.data['bankcode']::text
        when nullif(us_employee_bank_info.data['bankCode']::text, '') is not null then us_employee_bank_info.data['bankCode']::text
        when nullif(us_employee_bank_info.data['BankCode']::text, '') is not null then us_employee_bank_info.data['BankCode']::text
        when nullif(us_employee_bank_info.data['bankInstitutionNumber']::text, '') is not null then us_employee_bank_info.data['bankInstitutionNumber']::text
        when nullif(us_employee_bank_info.data['Branch number']::text, '') is not null then us_employee_bank_info.data['Branch number']::text
        when nullif(us_employee_bank_info.data['branchCode']::text, '') is not null then us_employee_bank_info.data['branchCode']::text
        when nullif(us_employee_bank_info.data['BranchCode']::text, '') is not null then us_employee_bank_info.data['BranchCode']::text
        when nullif(us_employee_bank_info.data['branchNumber']::text, '') is not null then us_employee_bank_info.data['branchNumber']::text
        when nullif(us_employee_bank_info.data['BranchNumber']::text, '') is not null then us_employee_bank_info.data['BranchNumber']::text
        when nullif(us_employee_bank_info.data['branchTransitNumber']::text, '') is not null then us_employee_bank_info.data['branchTransitNumber']::text
        when nullif(us_employee_bank_info.data['Ifsc']::text, '') is not null then us_employee_bank_info.data['Ifsc']::text
        when nullif(us_employee_bank_info.data['IFSC']::text, '') is not null then us_employee_bank_info.data['IFSC']::text
        when nullif(us_employee_bank_info.data['ifscBankBranch']::text, '') is not null then us_employee_bank_info.data['ifscBankBranch']::text
        when nullif(us_employee_bank_info.data['ifscCode']::text, '') is not null then us_employee_bank_info.data['ifscCode']::text
        when nullif(us_employee_bank_info.data['iin']::text, '') is not null then us_employee_bank_info.data['iin']::text
        when nullif(us_employee_bank_info.data['instituionNumber']::text, '') is not null then us_employee_bank_info.data['instituionNumber']::text
        when nullif(us_employee_bank_info.data['institution Number']::text, '') is not null then us_employee_bank_info.data['institution Number']::text
        when nullif(us_employee_bank_info.data['institutionNumber']::text, '') is not null then us_employee_bank_info.data['institutionNumber']::text
        when nullif(us_employee_bank_info.data['prefix']::text, '') is not null then us_employee_bank_info.data['prefix']::text
        when nullif(us_employee_bank_info.data['Rib Key']::text, '') is not null then us_employee_bank_info.data['Rib Key']::text
        when nullif(us_employee_bank_info.data['RIBKey']::text, '') is not null then us_employee_bank_info.data['RIBKey']::text
    end as bank_information_bank_code_2,

    case
        when nullif(us_employee_bank_info.data['agency']::text, '') is not null then us_employee_bank_info.data['agency']::text
        when nullif(us_employee_bank_info.data['Agency']::text, '') is not null then us_employee_bank_info.data['Agency']::text
        when nullif(us_employee_bank_info.data['bank']::text, '') is not null then us_employee_bank_info.data['bank']::text
        when nullif(us_employee_bank_info.data['Bank']::text, '') is not null then us_employee_bank_info.data['Bank']::text
        when nullif(us_employee_bank_info.data['bank']::text, '') is not null then us_employee_bank_info.data['bank']::text
        when nullif(us_employee_bank_info.data['Bank']::text, '') is not null then us_employee_bank_info.data['Bank']::text
        when nullif(us_employee_bank_info.data['bank_branch']::text, '') is not null then us_employee_bank_info.data['bank_branch']::text
        when nullif(us_employee_bank_info.data['bank_branch']::text, '') is not null then us_employee_bank_info.data['bank_branch']::text
        when nullif(us_employee_bank_info.data['bank_name']::text, '') is not null then us_employee_bank_info.data['bank_name']::text
        when nullif(us_employee_bank_info.data['bankname']::text, '') is not null then us_employee_bank_info.data['bankname']::text
        when nullif(us_employee_bank_info.data['bankName']::text, '') is not null then us_employee_bank_info.data['bankName']::text
        when nullif(us_employee_bank_info.data['BankName']::text, '') is not null then us_employee_bank_info.data['BankName']::text
        when nullif(us_employee_bank_info.data['beneficiarysBank']::text, '') is not null then us_employee_bank_info.data['beneficiarysBank']::text
        when nullif(us_employee_bank_info.data['beneficiarysBranch']::text, '') is not null then us_employee_bank_info.data['beneficiarysBranch']::text
        when nullif(us_employee_bank_info.data['branch']::text, '') is not null then us_employee_bank_info.data['branch']::text
        when nullif(us_employee_bank_info.data['instituion']::text, '') is not null then us_employee_bank_info.data['instituion']::text
        when nullif(us_employee_bank_info.data['institution']::text, '') is not null then us_employee_bank_info.data['institution']::text
        when nullif(us_employee_bank_info.data['Institution name']::text, '') is not null then us_employee_bank_info.data['Institution name']::text
        when nullif(us_employee_bank_info.data['institutional ID Number']::text, '') is not null then us_employee_bank_info.data['institutional ID Number']::text
    end as bank_information_bank_name,

    case
        when c.country = 'SG' and nullif(employee_contract_additional_info.id_number::text, '') is not null then 'ID number from contract additional info'
        when c.country = 'BE' and nullif(employee_contract_additional_info.social_security::text, '') is not null then 'Social Security from contract additional info'
        when nullif(employee_contract_additional_info.tax_payer_number::text, '') is not null then 'tax_payer_number from contract additional info'
        when nullif(employee_contract_additional_info.tax_id::text, '') is not null then 'tax_id from contract additional info'
        when nullif(c.data:additionalInfo:TIN::text, '') is not null then 'TIN from contract additional info'
        when nullif(us_employee_bank_info.data['taxID']::text, '') is not null then 'taxID from bank details'
    end as bank_information_tax_id_type,

    case
        when c.country = 'SG' and nullif(employee_contract_additional_info.id_number::text, '') is not null then employee_contract_additional_info.id_number::text
        when c.country = 'BE' and nullif(employee_contract_additional_info.social_security::text, '') is not null then employee_contract_additional_info.social_security::text
        when nullif(employee_contract_additional_info.tax_payer_number::text, '') is not null then employee_contract_additional_info.tax_payer_number::text
        when nullif(employee_contract_additional_info.tax_id::text, '') is not null then employee_contract_additional_info.tax_id::text
        when nullif(c.data:additionalInfo:TIN::text, '') is not null then c.data:additionalInfo:TIN::text
        when nullif(us_employee_bank_info.data['taxID']::text, '') is not null then us_employee_bank_info.data['taxID']::text
    end as bank_information_tax_id,
    nullif(strip_null_value(c.data['additionalInfo']['finnishPersonalIdNumber'])::text, '') as finnish_personal_id_number,

    us_employee_bank_info.updated_at as bank_info_updated_at

from {{ ref('stg_deel_public__contract') }} as c
    left join {{ ref('int_contracts') }} as int_c on c.contract_id = int_c.contract_id
    left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contract on c.contract_id = eor_contract.employee_contract_id
    left join {{ ref('int_eor_sow') }} as es on eor_contract.eor_contract_id = es.eor_contract_id and es.status = 'active'
    left join {{ ref('stg_deel_eor_experience__termination_flows') }} as tf
        on
            eor_contract.contract_id = tf.eor_contract_id
            and tf.status != 'CANCELLED'
    left join {{ ref('stg_deel_public__profile') }} as us_employee_profile on us_employee_profile.profile_id = COALESCE(eor_contract.employee_profile_id, c.contractor_profile_id)
    left join {{ ref('stg_deel_public__hris_profiles') }} as hris_p on c.hris_profile_id = hris_p.hris_profile_id
    left join {{ ref('stg_deel_public__addresses') }} as hp_address on hris_p.address_id = hp_address.address_id
    left join {{ ref('stg_deel_public__addresses') }} as p_address on us_employee_profile.address_id = p_address.address_id
    left join {{ ref('stg_deel_employment__employments') }} as us_employee_employment on c.contract_oid = us_employee_employment.contract_oid
    left join {{ ref('int_employee_contract_additional_info') }} as employee_contract_additional_info on eor_contract.employee_contract_id = employee_contract_additional_info.employee_contract_id
    left join {{ ref('stg_deel_employment__employment_terms') }} as us_employee_employment_active_term
        on
            us_employee_employment.employment_id = us_employee_employment_active_term.employment_id
            and us_employee_employment_active_term.status = 'ACTIVE'
    left join {{ ref('stg_deel_payments__method') }} as us_employee_bank_info
        on
            us_employee_bank_info.client_ref = us_employee_profile.profile_id::text
            and us_employee_bank_info.is_active_version = true
            and us_employee_bank_info.archived_at is null
    left join {{ ref('stg_deel_public__i9_sections_1') }} as i9_1
            on eor_contract.employee_contract_id = i9_1.contract_id
    left join {{ ref('stg_deel_public__i9_sections_2') }} as i9_2
        on eor_contract.employee_contract_id = i9_2.contract_id
    left join {{ ref('base_eor_employee_onboarding_flows') }} as onb
            on eor_contract.eor_contract_id = onb.eor_contract_id

    where c.contract_type != 'eor'
qualify row_number() over (partition by coalesce(eor_contract.contract_id, c.contract_id) order by us_employee_bank_info.funds_distribution desc, c.updated_at desc) = 1
