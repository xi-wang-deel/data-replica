-- int_contract_personal_information.sql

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
    c.contract_oid as employee_oid,
    IFF(eor_contract.contract_id is not null, 'eor', c.contract_type) as contract_type,
    us_employee_profile.first_name as first_name,
    us_employee_profile.last_name as last_name,
    c.data:additionalInfo:gender::text as gender,
    c.data:additionalInfo:socialSecurity::text as ssn,
    c.data:additionalInfo:nameChinese::text as name_chinese,
    c.data:additionalInfo:passportNumber::text as passport_number,
    TRY_TO_DATE(c.data:additionalInfo:passportValidateDate::text) as passport_validity_date,
    us_employee_profile.email as email,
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
        us_employee_profile.company_data:personal:phone
    ) as phone_number,
    us_employee_employment_active_term.job_title as job_title,
    COALESCE(es.salary, us_employee_employment_active_term.rate) as salary,
    COALESCE(es.currency, us_employee_employment_active_term.pay_currency) as salary_currency,
    us_employee_employment_active_term.rate as salary,
    us_employee_employment_active_term.pay_currency as salary_currency,
    coalesce(eor_contract.start_date, es.late_start_date, c.effective_date) as employment_start_date,
    coalesce(tf.end_date, es.end_date, c.completion_date) as employment_end_date,
    us_employee_bank_info.status as bank_information_status,
    case
        when us_employee_bank_info.data['A/C']::text is not null then 'A/C'
        when us_employee_bank_info.data['Account numbe']::text is not null then 'Account numbe'
        when us_employee_bank_info.data['Account number']::text is not null then 'Account number'
        when us_employee_bank_info.data['Account Number']::text is not null then 'Account Number'
        when us_employee_bank_info.data['account number']::text is not null then 'account number'
        when us_employee_bank_info.data['account_number']::text is not null then 'account_number'
        when us_employee_bank_info.data['accountNumber']::text is not null then 'accountNumber'
        when us_employee_bank_info.data['AccountNumber']::text is not null then 'AccountNumber'
        when us_employee_bank_info.data['accountNumberPhpAccountsOnly']::text is not null then 'accountNumberPhpAccountsOnly'
        when us_employee_bank_info.data['accountNumberRib']::text is not null then 'accountNumberRib'
        when us_employee_bank_info.data['bank account']::text is not null then 'bank account'
        when us_employee_bank_info.data['bank account number']::text is not null then 'bank account number'
        when us_employee_bank_info.data['bank_account']::text is not null then 'bank_account'
        when us_employee_bank_info.data['bankAccount']::text is not null then 'bankAccount'
        when us_employee_bank_info.data['bankaccountNumber']::text is not null then 'bankaccountNumber'
        when us_employee_bank_info.data['bankAccountNumber']::text is not null then 'bankAccountNumber'
        when us_employee_bank_info.data['bsb']::text is not null then 'bsb'
        when us_employee_bank_info.data['BSB']::text is not null then 'BSB'
        when us_employee_bank_info.data['bsbCode']::text is not null then 'bsbCode'
        when us_employee_bank_info.data['clabe']::text is not null then 'clabe'
        when us_employee_bank_info.data['Clabe']::text is not null then 'Clabe'
        when us_employee_bank_info.data['CLABE']::text is not null then 'CLABE'
        when us_employee_bank_info.data['CPF']::text is not null then 'CPF'
        when us_employee_bank_info.data['cpfCnpj']::text is not null then 'cpfCnpj'
        when us_employee_bank_info.data['Elektronisk IBAN-kontonummer']::text is not null then 'Elektronisk IBAN-kontonummer'
        when us_employee_bank_info.data['iban']::text is not null then 'iban'
        when us_employee_bank_info.data['Iban']::text is not null then 'Iban'
        when us_employee_bank_info.data['IBAN']::text is not null then 'IBAN'
        when us_employee_bank_info.data['ibanAccountNumber']::text is not null then 'ibanAccountNumber'
        when us_employee_bank_info.data['Norwegian account number']::text is not null then 'Norwegian account number'
        when us_employee_bank_info.data['Numer IBAN BNP Paribas:']::text is not null then 'Numer IBAN BNP Paribas:'
        when us_employee_bank_info.data['Papirformatert IBAN-kontonummer:']::text is not null then 'Papirformatert IBAN-kontonummer:'
        when us_employee_bank_info.data['recipientsIban']::text is not null then 'recipientsIban'
    end as bank_information_account_number_type,

    case
        when us_employee_bank_info.data['A/C']::text is not null then us_employee_bank_info.data['A/C']::text
        when us_employee_bank_info.data['Account numbe']::text is not null then us_employee_bank_info.data['Account numbe']::text
        when us_employee_bank_info.data['Account number']::text is not null then us_employee_bank_info.data['Account number']::text
        when us_employee_bank_info.data['Account Number']::text is not null then us_employee_bank_info.data['Account Number']::text
        when us_employee_bank_info.data['account number']::text is not null then us_employee_bank_info.data['account number']::text
        when us_employee_bank_info.data['account_number']::text is not null then us_employee_bank_info.data['account_number']::text
        when us_employee_bank_info.data['accountNumber']::text is not null then us_employee_bank_info.data['accountNumber']::text
        when us_employee_bank_info.data['AccountNumber']::text is not null then us_employee_bank_info.data['AccountNumber']::text
        when
            us_employee_bank_info.data['accountNumberPhpAccountsOnly']::text is not null
            then us_employee_bank_info.data['accountNumberPhpAccountsOnly']::text
        when us_employee_bank_info.data['accountNumberRib']::text is not null then us_employee_bank_info.data['accountNumberRib']::text
        when us_employee_bank_info.data['bank account']::text is not null then us_employee_bank_info.data['bank account']::text
        when us_employee_bank_info.data['bank account number']::text is not null then us_employee_bank_info.data['bank account number']::text
        when us_employee_bank_info.data['bank_account']::text is not null then us_employee_bank_info.data['bank_account']::text
        when us_employee_bank_info.data['bankAccount']::text is not null then us_employee_bank_info.data['bankAccount']::text
        when us_employee_bank_info.data['bankaccountNumber']::text is not null then us_employee_bank_info.data['bankaccountNumber']::text
        when us_employee_bank_info.data['bankAccountNumber']::text is not null then us_employee_bank_info.data['bankAccountNumber']::text
        when us_employee_bank_info.data['bsb']::text is not null then us_employee_bank_info.data['bsb']::text
        when us_employee_bank_info.data['BSB']::text is not null then us_employee_bank_info.data['BSB']::text
        when us_employee_bank_info.data['bsbCode']::text is not null then us_employee_bank_info.data['bsbCode']::text
        when us_employee_bank_info.data['clabe']::text is not null then us_employee_bank_info.data['clabe']::text
        when us_employee_bank_info.data['Clabe']::text is not null then us_employee_bank_info.data['Clabe']::text
        when us_employee_bank_info.data['CLABE']::text is not null then us_employee_bank_info.data['CLABE']::text
        when us_employee_bank_info.data['CPF']::text is not null then us_employee_bank_info.data['CPF']::text
        when us_employee_bank_info.data['cpfCnpj']::text is not null then us_employee_bank_info.data['cpfCnpj']::text
        when
            us_employee_bank_info.data['Elektronisk IBAN-kontonummer']::text is not null
            then us_employee_bank_info.data['Elektronisk IBAN-kontonummer']::text
        when us_employee_bank_info.data['iban']::text is not null then us_employee_bank_info.data['iban']::text
        when us_employee_bank_info.data['Iban']::text is not null then us_employee_bank_info.data['Iban']::text
        when us_employee_bank_info.data['IBAN']::text is not null then us_employee_bank_info.data['IBAN']::text
        when us_employee_bank_info.data['ibanAccountNumber']::text is not null then us_employee_bank_info.data['ibanAccountNumber']::text
        when
            us_employee_bank_info.data['Norwegian account number']::text is not null
            then us_employee_bank_info.data['Norwegian account number']::text
        when us_employee_bank_info.data['Numer IBAN BNP Paribas:']::text is not null then us_employee_bank_info.data['Numer IBAN BNP Paribas:']::text
        when
            us_employee_bank_info.data['Papirformatert IBAN-kontonummer:']::text is not null
            then us_employee_bank_info.data['Papirformatert IBAN-kontonummer:']::text
        when us_employee_bank_info.data['recipientsIban']::text is not null then us_employee_bank_info.data['recipientsIban']::text
    end as bank_information_account_number,

    case
        when us_employee_bank_info.data['abartn']::text is not null then 'abartn'
        when us_employee_bank_info.data['ACH']::text is not null then 'ACH'
        when us_employee_bank_info.data['achRoutingNumber']::text is not null then 'achRoutingNumber'
        when us_employee_bank_info.data['ACHRoutingNumber']::text is not null then 'ACHRoutingNumber'
        when us_employee_bank_info.data['Bank code Bic Swift:']::text is not null then 'Bank code Bic Swift:'
        when us_employee_bank_info.data['bankCodeBicSwift']::text is not null then 'bankCodeBicSwift'
        when us_employee_bank_info.data['bankRoutingNumber']::text is not null then 'bankRoutingNumber'
        when us_employee_bank_info.data['bic']::text is not null then 'bic'
        when us_employee_bank_info.data['Bic']::text is not null then 'Bic'
        when us_employee_bank_info.data['BIC']::text is not null then 'BIC'
        when us_employee_bank_info.data['Bic/Swift']::text is not null then 'Bic/Swift'
        when us_employee_bank_info.data['BicSwiftCode']::text is not null then 'BicSwiftCode'
        when us_employee_bank_info.data['clearingNumber']::text is not null then 'clearingNumber'
        when us_employee_bank_info.data['cnapsCode']::text is not null then 'cnapsCode'
        when us_employee_bank_info.data['recipientsBankNameBicSwift']::text is not null then 'recipientsBankNameBicSwift'
        when us_employee_bank_info.data['routing']::text is not null then 'routing'
        when us_employee_bank_info.data['Routing No']::text is not null then 'Routing No'
        when us_employee_bank_info.data['RoutingNumber']::text is not null then 'RoutingNumber'
        when us_employee_bank_info.data['sort']::text is not null then 'sort'
        when us_employee_bank_info.data['sortCode']::text is not null then 'sortCode'
        when us_employee_bank_info.data['SortCode']::text is not null then 'SortCode'
        when us_employee_bank_info.data['swift']::text is not null then 'swift'
        when us_employee_bank_info.data['Swift']::text is not null then 'Swift'
        when us_employee_bank_info.data['SWIFT']::text is not null then 'SWIFT'
        when us_employee_bank_info.data['Swift:Bic']::text is not null then 'Swift:Bic'
        when us_employee_bank_info.data['SWIFT/BIC BNP Paribas']::text is not null then 'SWIFT/BIC BNP Paribas'
        when us_employee_bank_info.data['swiftBic']::text is not null then 'swiftBic'
        when us_employee_bank_info.data['swiftBicCode']::text is not null then 'swiftBicCode'
        when us_employee_bank_info.data['swiftBICCode']::text is not null then 'swiftBICCode'
        when us_employee_bank_info.data['swiftCode']::text is not null then 'swiftCode'
        when us_employee_bank_info.data['transit']::text is not null then 'transit'
        when us_employee_bank_info.data['transit Number']::text is not null then 'transit Number'
        when us_employee_bank_info.data['transitNumber']::text is not null then 'transitNumber'
        when us_employee_bank_info.data['Uk Sort Code']::text is not null then 'Uk Sort Code'
        when us_employee_bank_info.data['ukSortCode']::text is not null then 'ukSortCode'
    end as bank_information_bank_code_1_type,

    case
        when us_employee_bank_info.data['abartn']::text is not null then us_employee_bank_info.data['abartn']::text
        when us_employee_bank_info.data['ACH']::text is not null then us_employee_bank_info.data['ACH']::text
        when us_employee_bank_info.data['achRoutingNumber']::text is not null then us_employee_bank_info.data['achRoutingNumber']::text
        when us_employee_bank_info.data['ACHRoutingNumber']::text is not null then us_employee_bank_info.data['ACHRoutingNumber']::text
        when us_employee_bank_info.data['Bank code Bic Swift:']::text is not null then us_employee_bank_info.data['Bank code Bic Swift:']::text
        when us_employee_bank_info.data['bankCodeBicSwift']::text is not null then us_employee_bank_info.data['bankCodeBicSwift']::text
        when us_employee_bank_info.data['bankRoutingNumber']::text is not null then us_employee_bank_info.data['bankRoutingNumber']::text
        when us_employee_bank_info.data['bic']::text is not null then us_employee_bank_info.data['bic']::text
        when us_employee_bank_info.data['Bic']::text is not null then us_employee_bank_info.data['Bic']::text
        when us_employee_bank_info.data['BIC']::text is not null then us_employee_bank_info.data['BIC']::text
        when us_employee_bank_info.data['Bic/Swift']::text is not null then us_employee_bank_info.data['Bic/Swift']::text
        when us_employee_bank_info.data['BicSwiftCode']::text is not null then us_employee_bank_info.data['BicSwiftCode']::text
        when us_employee_bank_info.data['clearingNumber']::text is not null then us_employee_bank_info.data['clearingNumber']::text
        when us_employee_bank_info.data['cnapsCode']::text is not null then us_employee_bank_info.data['cnapsCode']::text
        when
            us_employee_bank_info.data['recipientsBankNameBicSwift']::text is not null
            then us_employee_bank_info.data['recipientsBankNameBicSwift']::text
        when us_employee_bank_info.data['routing']::text is not null then us_employee_bank_info.data['routing']::text
        when us_employee_bank_info.data['Routing No']::text is not null then us_employee_bank_info.data['Routing No']::text
        when us_employee_bank_info.data['RoutingNumber']::text is not null then us_employee_bank_info.data['RoutingNumber']::text
        when us_employee_bank_info.data['sort']::text is not null then us_employee_bank_info.data['sort']::text
        when us_employee_bank_info.data['sortCode']::text is not null then us_employee_bank_info.data['sortCode']::text
        when us_employee_bank_info.data['SortCode']::text is not null then us_employee_bank_info.data['SortCode']::text
        when us_employee_bank_info.data['swift']::text is not null then us_employee_bank_info.data['swift']::text
        when us_employee_bank_info.data['Swift']::text is not null then us_employee_bank_info.data['Swift']::text
        when us_employee_bank_info.data['SWIFT']::text is not null then us_employee_bank_info.data['SWIFT']::text
        when us_employee_bank_info.data['Swift:Bic']::text is not null then us_employee_bank_info.data['Swift:Bic']::text
        when us_employee_bank_info.data['SWIFT/BIC BNP Paribas']::text is not null then us_employee_bank_info.data['SWIFT/BIC BNP Paribas']::text
        when us_employee_bank_info.data['swiftBic']::text is not null then us_employee_bank_info.data['swiftBic']::text
        when us_employee_bank_info.data['swiftBicCode']::text is not null then us_employee_bank_info.data['swiftBicCode']::text
        when us_employee_bank_info.data['swiftBICCode']::text is not null then us_employee_bank_info.data['swiftBICCode']::text
        when us_employee_bank_info.data['swiftCode']::text is not null then us_employee_bank_info.data['swiftCode']::text
        when us_employee_bank_info.data['transit']::text is not null then us_employee_bank_info.data['transit']::text
        when us_employee_bank_info.data['transit Number']::text is not null then us_employee_bank_info.data['transit Number']::text
        when us_employee_bank_info.data['transitNumber']::text is not null then us_employee_bank_info.data['transitNumber']::text
        when us_employee_bank_info.data['Uk Sort Code']::text is not null then us_employee_bank_info.data['Uk Sort Code']::text
        when us_employee_bank_info.data['ukSortCode']::text is not null then us_employee_bank_info.data['ukSortCode']::text
    end as bank_information_bank_code_1,

    case
        when us_employee_bank_info.data['accountPrefixOptional']::text is not null then 'accountPrefixOptional'
        when us_employee_bank_info.data['bank_code']::text is not null then 'bank_code'
        when us_employee_bank_info.data['bankBranchcode']::text is not null then 'bankBranchcode'
        when us_employee_bank_info.data['bankBranchCode']::text is not null then 'bankBranchCode'
        when us_employee_bank_info.data['bankcode']::text is not null then 'bankcode'
        when us_employee_bank_info.data['bankCode']::text is not null then 'bankCode'
        when us_employee_bank_info.data['BankCode']::text is not null then 'BankCode'
        when us_employee_bank_info.data['bankInstitutionNumber']::text is not null then 'bankInstitutionNumber'
        when us_employee_bank_info.data['Branch number']::text is not null then 'Branch number'
        when us_employee_bank_info.data['branchCode']::text is not null then 'branchCode'
        when us_employee_bank_info.data['BranchCode']::text is not null then 'BranchCode'
        when us_employee_bank_info.data['branchNumber']::text is not null then 'branchNumber'
        when us_employee_bank_info.data['BranchNumber']::text is not null then 'BranchNumber'
        when us_employee_bank_info.data['branchTransitNumber']::text is not null then 'branchTransitNumber'
        when us_employee_bank_info.data['Ifsc']::text is not null then 'Ifsc'
        when us_employee_bank_info.data['IFSC']::text is not null then 'IFSC'
        when us_employee_bank_info.data['ifscBankBranch']::text is not null then 'ifscBankBranch'
        when us_employee_bank_info.data['ifscCode']::text is not null then 'ifscCode'
        when us_employee_bank_info.data['iin']::text is not null then 'iin'
        when us_employee_bank_info.data['instituionNumber']::text is not null then 'instituionNumber'
        when us_employee_bank_info.data['institution Number']::text is not null then 'institution Number'
        when us_employee_bank_info.data['institutionNumber']::text is not null then 'institutionNumber'
        when us_employee_bank_info.data['prefix']::text is not null then 'prefix'
        when us_employee_bank_info.data['Rib Key']::text is not null then 'Rib Key'
        when us_employee_bank_info.data['RIBKey']::text is not null then 'RIBKey'
    end as bank_information_bank_code_2_type,

    case
        when us_employee_bank_info.data['accountPrefixOptional']::text is not null then us_employee_bank_info.data['accountPrefixOptional']::text
        when us_employee_bank_info.data['bank_code']::text is not null then us_employee_bank_info.data['bank_code']::text
        when us_employee_bank_info.data['bankBranchcode']::text is not null then us_employee_bank_info.data['bankBranchcode']::text
        when us_employee_bank_info.data['bankBranchCode']::text is not null then us_employee_bank_info.data['bankBranchCode']::text
        when us_employee_bank_info.data['bankcode']::text is not null then us_employee_bank_info.data['bankcode']::text
        when us_employee_bank_info.data['bankCode']::text is not null then us_employee_bank_info.data['bankCode']::text
        when us_employee_bank_info.data['BankCode']::text is not null then us_employee_bank_info.data['BankCode']::text
        when us_employee_bank_info.data['bankInstitutionNumber']::text is not null then us_employee_bank_info.data['bankInstitutionNumber']::text
        when us_employee_bank_info.data['Branch number']::text is not null then us_employee_bank_info.data['Branch number']::text
        when us_employee_bank_info.data['branchCode']::text is not null then us_employee_bank_info.data['branchCode']::text
        when us_employee_bank_info.data['BranchCode']::text is not null then us_employee_bank_info.data['BranchCode']::text
        when us_employee_bank_info.data['branchNumber']::text is not null then us_employee_bank_info.data['branchNumber']::text
        when us_employee_bank_info.data['BranchNumber']::text is not null then us_employee_bank_info.data['BranchNumber']::text
        when us_employee_bank_info.data['branchTransitNumber']::text is not null then us_employee_bank_info.data['branchTransitNumber']::text
        when us_employee_bank_info.data['Ifsc']::text is not null then us_employee_bank_info.data['Ifsc']::text
        when us_employee_bank_info.data['IFSC']::text is not null then us_employee_bank_info.data['IFSC']::text
        when us_employee_bank_info.data['ifscBankBranch']::text is not null then us_employee_bank_info.data['ifscBankBranch']::text
        when us_employee_bank_info.data['ifscCode']::text is not null then us_employee_bank_info.data['ifscCode']::text
        when us_employee_bank_info.data['iin']::text is not null then us_employee_bank_info.data['iin']::text
        when us_employee_bank_info.data['instituionNumber']::text is not null then us_employee_bank_info.data['instituionNumber']::text
        when us_employee_bank_info.data['institution Number']::text is not null then us_employee_bank_info.data['institution Number']::text
        when us_employee_bank_info.data['institutionNumber']::text is not null then us_employee_bank_info.data['institutionNumber']::text
        when us_employee_bank_info.data['prefix']::text is not null then us_employee_bank_info.data['prefix']::text
        when us_employee_bank_info.data['Rib Key']::text is not null then us_employee_bank_info.data['Rib Key']::text
        when us_employee_bank_info.data['RIBKey']::text is not null then us_employee_bank_info.data['RIBKey']::text
    end as bank_information_bank_code_2,

    case
        when us_employee_bank_info.data['agency']::text is not null then us_employee_bank_info.data['agency']::text
        when us_employee_bank_info.data['Agency']::text is not null then us_employee_bank_info.data['Agency']::text
        when us_employee_bank_info.data['bank']::text is not null then us_employee_bank_info.data['bank']::text
        when us_employee_bank_info.data['Bank']::text is not null then us_employee_bank_info.data['Bank']::text
        when us_employee_bank_info.data['bank']::text is not null then us_employee_bank_info.data['bank']::text
        when us_employee_bank_info.data['Bank']::text is not null then us_employee_bank_info.data['Bank']::text
        when us_employee_bank_info.data['bank_branch']::text is not null then us_employee_bank_info.data['bank_branch']::text
        when us_employee_bank_info.data['bank_branch']::text is not null then us_employee_bank_info.data['bank_branch']::text
        when us_employee_bank_info.data['bank_name']::text is not null then us_employee_bank_info.data['bank_name']::text
        when us_employee_bank_info.data['bankname']::text is not null then us_employee_bank_info.data['bankname']::text
        when us_employee_bank_info.data['bankName']::text is not null then us_employee_bank_info.data['bankName']::text
        when us_employee_bank_info.data['BankName']::text is not null then us_employee_bank_info.data['BankName']::text
        when us_employee_bank_info.data['beneficiarysBank']::text is not null then us_employee_bank_info.data['beneficiarysBank']::text
        when us_employee_bank_info.data['beneficiarysBranch']::text is not null then us_employee_bank_info.data['beneficiarysBranch']::text
        when us_employee_bank_info.data['branch']::text is not null then us_employee_bank_info.data['branch']::text
        when us_employee_bank_info.data['instituion']::text is not null then us_employee_bank_info.data['instituion']::text
        when us_employee_bank_info.data['institution']::text is not null then us_employee_bank_info.data['institution']::text
        when us_employee_bank_info.data['Institution name']::text is not null then us_employee_bank_info.data['Institution name']::text
        when us_employee_bank_info.data['institutional ID Number']::text is not null then us_employee_bank_info.data['institutional ID Number']::text
    end as bank_information_bank_name,
    us_employee_bank_info.updated_at as bank_info_updated_at

from {{ ref('stg_deel_public__contract') }} as c
    left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contract on c.contract_id = eor_contract.employee_contract_id
    left join {{ ref('stg_deel_public_eor__eor_sow') }} as es on eor_contract.contract_id = es.eor_contract_id and es.status = 'ACTIVE'
    left join {{ ref('stg_deel_eor_experience__termination_flows') }} as tf
        on
            eor_contract.contract_id = tf.eor_contract_id
            and tf.status != 'CANCELLED'
    left join {{ ref('stg_deel_public__profile') }} as us_employee_profile on us_employee_profile.profile_id = COALESCE(eor_contract.employee_profile_id, c.contractor_profile_id)
    left join {{ ref('stg_deel_public__hris_profiles') }} as hris_p on c.hris_profile_id = hris_p.hris_profile_id
    left join {{ ref('stg_deel_public__addresses') }} as hp_address on hris_p.address_id = hp_address.address_id
    left join {{ ref('stg_deel_public__addresses') }} as p_address on us_employee_profile.address_id = p_address.address_id
    left join {{ ref('stg_deel_employment__employments') }} as us_employee_employment on c.contract_oid = us_employee_employment.contract_oid
    left join {{ ref('stg_deel_employment__employment_terms') }} as us_employee_employment_active_term
        on
            us_employee_employment.employment_id = us_employee_employment_active_term.employment_id
            and us_employee_employment_active_term.status = 'ACTIVE'
    left join {{ ref('stg_deel_payments__method') }} as us_employee_bank_info
        on
            us_employee_bank_info.client_ref = us_employee_profile.profile_id::text
            and us_employee_bank_info.is_active_version = true
            and us_employee_bank_info.archived_at is null
    where c.contract_type != 'eor'
qualify row_number() over (partition by coalesce(eor_contract.contract_id, c.contract_id) order by c.updated_at) = 1


