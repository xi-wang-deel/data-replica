-- dim_employee_bank_info.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        employee_bank_info_id,
        employee_profile_id,
        status,
        case
            when payload['A/C']::text is not null then 'A/C'
            when payload['Account numbe']::text is not null then 'Account numbe'
            when payload['Account number']::text is not null then 'Account number'
            when payload['Account Number']::text is not null then 'Account Number'
            when payload['account number']::text is not null then 'account number'
            when payload['account_number']::text is not null then 'account_number'
            when payload['accountNumber']::text is not null then 'accountNumber'
            when payload['AccountNumber']::text is not null then 'AccountNumber'
            when payload['accountNumberPhpAccountsOnly']::text is not null then 'accountNumberPhpAccountsOnly'
            when payload['accountNumberRib']::text is not null then 'accountNumberRib'
            when payload['bank account']::text is not null then 'bank account'
            when payload['bank account number']::text is not null then 'bank account number'
            when payload['bank_account']::text is not null then 'bank_account'
            when payload['bankAccount']::text is not null then 'bankAccount'
            when payload['bankaccountNumber']::text is not null then 'bankaccountNumber'
            when payload['bankAccountNumber']::text is not null then 'bankAccountNumber'
            when payload['bsb']::text is not null then 'bsb'
            when payload['BSB']::text is not null then 'BSB'
            when payload['bsbCode']::text is not null then 'bsbCode'
            when payload['clabe']::text is not null then 'clabe'
            when payload['Clabe']::text is not null then 'Clabe'
            when payload['CLABE']::text is not null then 'CLABE'
            when payload['CPF']::text is not null then 'CPF'
            when payload['cpfCnpj']::text is not null then 'cpfCnpj'
            when payload['Elektronisk IBAN-kontonummer']::text is not null then 'Elektronisk IBAN-kontonummer'
            when payload['iban']::text is not null then 'iban'
            when payload['Iban']::text is not null then 'Iban'
            when payload['IBAN']::text is not null then 'IBAN'
            when payload['ibanAccountNumber']::text is not null then 'ibanAccountNumber'
            when payload['Norwegian account number']::text is not null then 'Norwegian account number'
            when payload['Numer IBAN BNP Paribas:']::text is not null then 'Numer IBAN BNP Paribas:'
            when payload['Papirformatert IBAN-kontonummer:']::text is not null then 'Papirformatert IBAN-kontonummer:'
            when payload['recipientsIban']::text is not null then 'recipientsIban'
        end as account_number_type,

        case
            when payload['A/C']::text is not null then payload['A/C']::text
            when payload['Account numbe']::text is not null then payload['Account numbe']::text
            when payload['Account number']::text is not null then payload['Account number']::text
            when payload['Account Number']::text is not null then payload['Account Number']::text
            when payload['account number']::text is not null then payload['account number']::text
            when payload['account_number']::text is not null then payload['account_number']::text
            when payload['accountNumber']::text is not null then payload['accountNumber']::text
            when payload['AccountNumber']::text is not null then payload['AccountNumber']::text
            when payload['accountNumberPhpAccountsOnly']::text is not null then payload['accountNumberPhpAccountsOnly']::text
            when payload['accountNumberRib']::text is not null then payload['accountNumberRib']::text
            when payload['bank account']::text is not null then payload['bank account']::text
            when payload['bank account number']::text is not null then payload['bank account number']::text
            when payload['bank_account']::text is not null then payload['bank_account']::text
            when payload['bankAccount']::text is not null then payload['bankAccount']::text
            when payload['bankaccountNumber']::text is not null then payload['bankaccountNumber']::text
            when payload['bankAccountNumber']::text is not null then payload['bankAccountNumber']::text
            when payload['bsb']::text is not null then payload['bsb']::text
            when payload['BSB']::text is not null then payload['BSB']::text
            when payload['bsbCode']::text is not null then payload['bsbCode']::text
            when payload['clabe']::text is not null then payload['clabe']::text
            when payload['Clabe']::text is not null then payload['Clabe']::text
            when payload['CLABE']::text is not null then payload['CLABE']::text
            when payload['CPF']::text is not null then payload['CPF']::text
            when payload['cpfCnpj']::text is not null then payload['cpfCnpj']::text
            when payload['Elektronisk IBAN-kontonummer']::text is not null then payload['Elektronisk IBAN-kontonummer']::text
            when payload['iban']::text is not null then payload['iban']::text
            when payload['Iban']::text is not null then payload['Iban']::text
            when payload['IBAN']::text is not null then payload['IBAN']::text
            when payload['ibanAccountNumber']::text is not null then payload['ibanAccountNumber']::text
            when payload['Norwegian account number']::text is not null then payload['Norwegian account number']::text
            when payload['Numer IBAN BNP Paribas:']::text is not null then payload['Numer IBAN BNP Paribas:']::text
            when payload['Papirformatert IBAN-kontonummer:']::text is not null then payload['Papirformatert IBAN-kontonummer:']::text
            when payload['recipientsIban']::text is not null then payload['recipientsIban']::text
        end as account_number,

        case
            when payload['abartn']::text is not null then 'abartn'
            when payload['ACH']::text is not null then 'ACH'
            when payload['achRoutingNumber']::text is not null then 'achRoutingNumber'
            when payload['ACHRoutingNumber']::text is not null then 'ACHRoutingNumber'
            when payload['Bank code Bic Swift:']::text is not null then 'Bank code Bic Swift:'
            when payload['bankCodeBicSwift']::text is not null then 'bankCodeBicSwift'
            when payload['bankRoutingNumber']::text is not null then 'bankRoutingNumber'
            when payload['bic']::text is not null then 'bic'
            when payload['Bic']::text is not null then 'Bic'
            when payload['BIC']::text is not null then 'BIC'
            when payload['Bic/Swift']::text is not null then 'Bic/Swift'
            when payload['BicSwiftCode']::text is not null then 'BicSwiftCode'
            when payload['clearingNumber']::text is not null then 'clearingNumber'
            when payload['cnapsCode']::text is not null then 'cnapsCode'
            when payload['recipientsBankNameBicSwift']::text is not null then 'recipientsBankNameBicSwift'
            when payload['routing']::text is not null then 'routing'
            when payload['Routing No']::text is not null then 'Routing No'
            when payload['RoutingNumber']::text is not null then 'RoutingNumber'
            when payload['sort']::text is not null then 'sort'
            when payload['sortCode']::text is not null then 'sortCode'
            when payload['SortCode']::text is not null then 'SortCode'
            when payload['swift']::text is not null then 'swift'
            when payload['Swift']::text is not null then 'Swift'
            when payload['SWIFT']::text is not null then 'SWIFT'
            when payload['Swift:Bic']::text is not null then 'Swift:Bic'
            when payload['SWIFT/BIC BNP Paribas']::text is not null then 'SWIFT/BIC BNP Paribas'
            when payload['swiftBic']::text is not null then 'swiftBic'
            when payload['swiftBicCode']::text is not null then 'swiftBicCode'
            when payload['swiftBICCode']::text is not null then 'swiftBICCode'
            when payload['swiftCode']::text is not null then 'swiftCode'
            when payload['transit']::text is not null then 'transit'
            when payload['transit Number']::text is not null then 'transit Number'
            when payload['transitNumber']::text is not null then 'transitNumber'
            when payload['Uk Sort Code']::text is not null then 'Uk Sort Code'
            when payload['ukSortCode']::text is not null then 'ukSortCode'
        end as bank_code_1_type,

        case
            when payload['abartn']::text is not null then payload['abartn']::text
            when payload['ACH']::text is not null then payload['ACH']::text
            when payload['achRoutingNumber']::text is not null then payload['achRoutingNumber']::text
            when payload['ACHRoutingNumber']::text is not null then payload['ACHRoutingNumber']::text
            when payload['Bank code Bic Swift:']::text is not null then payload['Bank code Bic Swift:']::text
            when payload['bankCodeBicSwift']::text is not null then payload['bankCodeBicSwift']::text
            when payload['bankRoutingNumber']::text is not null then payload['bankRoutingNumber']::text
            when payload['bic']::text is not null then payload['bic']::text
            when payload['Bic']::text is not null then payload['Bic']::text
            when payload['BIC']::text is not null then payload['BIC']::text
            when payload['Bic/Swift']::text is not null then payload['Bic/Swift']::text
            when payload['BicSwiftCode']::text is not null then payload['BicSwiftCode']::text
            when payload['clearingNumber']::text is not null then payload['clearingNumber']::text
            when payload['cnapsCode']::text is not null then payload['cnapsCode']::text
            when payload['recipientsBankNameBicSwift']::text is not null then payload['recipientsBankNameBicSwift']::text
            when payload['routing']::text is not null then payload['routing']::text
            when payload['Routing No']::text is not null then payload['Routing No']::text
            when payload['RoutingNumber']::text is not null then payload['RoutingNumber']::text
            when payload['sort']::text is not null then payload['sort']::text
            when payload['sortCode']::text is not null then payload['sortCode']::text
            when payload['SortCode']::text is not null then payload['SortCode']::text
            when payload['swift']::text is not null then payload['swift']::text
            when payload['Swift']::text is not null then payload['Swift']::text
            when payload['SWIFT']::text is not null then payload['SWIFT']::text
            when payload['Swift:Bic']::text is not null then payload['Swift:Bic']::text
            when payload['SWIFT/BIC BNP Paribas']::text is not null then payload['SWIFT/BIC BNP Paribas']::text
            when payload['swiftBic']::text is not null then payload['swiftBic']::text
            when payload['swiftBicCode']::text is not null then payload['swiftBicCode']::text
            when payload['swiftBICCode']::text is not null then payload['swiftBICCode']::text
            when payload['swiftCode']::text is not null then payload['swiftCode']::text
            when payload['transit']::text is not null then payload['transit']::text
            when payload['transit Number']::text is not null then payload['transit Number']::text
            when payload['transitNumber']::text is not null then payload['transitNumber']::text
            when payload['Uk Sort Code']::text is not null then payload['Uk Sort Code']::text
            when payload['ukSortCode']::text is not null then payload['ukSortCode']::text
        end as bank_code_1,

        case
            when payload['accountPrefixOptional']::text is not null then 'accountPrefixOptional'
            when payload['bank_code']::text is not null then 'bank_code'
            when payload['bankBranchcode']::text is not null then 'bankBranchcode'
            when payload['bankBranchCode']::text is not null then 'bankBranchCode'
            when payload['bankcode']::text is not null then 'bankcode'
            when payload['bankCode']::text is not null then 'bankCode'
            when payload['BankCode']::text is not null then 'BankCode'
            when payload['bankInstitutionNumber']::text is not null then 'bankInstitutionNumber'
            when payload['Branch number']::text is not null then 'Branch number'
            when payload['branchCode']::text is not null then 'branchCode'
            when payload['BranchCode']::text is not null then 'BranchCode'
            when payload['branchNumber']::text is not null then 'branchNumber'
            when payload['BranchNumber']::text is not null then 'BranchNumber'
            when payload['branchTransitNumber']::text is not null then 'branchTransitNumber'
            when payload['Ifsc']::text is not null then 'Ifsc'
            when payload['IFSC']::text is not null then 'IFSC'
            when payload['ifscBankBranch']::text is not null then 'ifscBankBranch'
            when payload['ifscCode']::text is not null then 'ifscCode'
            when payload['iin']::text is not null then 'iin'
            when payload['instituionNumber']::text is not null then 'instituionNumber'
            when payload['institution Number']::text is not null then 'institution Number'
            when payload['institutionNumber']::text is not null then 'institutionNumber'
            when payload['prefix']::text is not null then 'prefix'
            when payload['Rib Key']::text is not null then 'Rib Key'
            when payload['RIBKey']::text is not null then 'RIBKey'
        end as bank_code_2_type,

        case
            when payload['accountPrefixOptional']::text is not null then payload['accountPrefixOptional']::text
            when payload['bank_code']::text is not null then payload['bank_code']::text
            when payload['bankBranchcode']::text is not null then payload['bankBranchcode']::text
            when payload['bankBranchCode']::text is not null then payload['bankBranchCode']::text
            when payload['bankcode']::text is not null then payload['bankcode']::text
            when payload['bankCode']::text is not null then payload['bankCode']::text
            when payload['BankCode']::text is not null then payload['BankCode']::text
            when payload['bankInstitutionNumber']::text is not null then payload['bankInstitutionNumber']::text
            when payload['Branch number']::text is not null then payload['Branch number']::text
            when payload['branchCode']::text is not null then payload['branchCode']::text
            when payload['BranchCode']::text is not null then payload['BranchCode']::text
            when payload['branchNumber']::text is not null then payload['branchNumber']::text
            when payload['BranchNumber']::text is not null then payload['BranchNumber']::text
            when payload['branchTransitNumber']::text is not null then payload['branchTransitNumber']::text
            when payload['Ifsc']::text is not null then payload['Ifsc']::text
            when payload['IFSC']::text is not null then payload['IFSC']::text
            when payload['ifscBankBranch']::text is not null then payload['ifscBankBranch']::text
            when payload['ifscCode']::text is not null then payload['ifscCode']::text
            when payload['iin']::text is not null then payload['iin']::text
            when payload['instituionNumber']::text is not null then payload['instituionNumber']::text
            when payload['institution Number']::text is not null then payload['institution Number']::text
            when payload['institutionNumber']::text is not null then payload['institutionNumber']::text
            when payload['prefix']::text is not null then payload['prefix']::text
            when payload['Rib Key']::text is not null then payload['Rib Key']::text
            when payload['RIBKey']::text is not null then payload['RIBKey']::text
        end as bank_code_2,

        case
            when payload['agency']::text is not null then payload['agency']::text
            when payload['Agency']::text is not null then payload['Agency']::text
            when payload['bank']::text is not null then payload['bank']::text
            when payload['Bank']::text is not null then payload['Bank']::text
            when payload['bank']::text is not null then payload['bank']::text
            when payload['Bank']::text is not null then payload['Bank']::text
            when payload['bank_branch']::text is not null then payload['bank_branch']::text
            when payload['bank_branch']::text is not null then payload['bank_branch']::text
            when payload['bank_name']::text is not null then payload['bank_name']::text
            when payload['bankname']::text is not null then payload['bankname']::text
            when payload['bankName']::text is not null then payload['bankName']::text
            when payload['BankName']::text is not null then payload['BankName']::text
            when payload['beneficiarysBank']::text is not null then payload['beneficiarysBank']::text
            when payload['beneficiarysBranch']::text is not null then payload['beneficiarysBranch']::text
            when payload['branch']::text is not null then payload['branch']::text
            when payload['instituion']::text is not null then payload['instituion']::text
            when payload['institution']::text is not null then payload['institution']::text
            when payload['Institution name']::text is not null then payload['Institution name']::text
            when payload['institutional ID Number']::text is not null then payload['institutional ID Number']::text
        end as bank_name,

        case
            when payload['account_type']::text is not null then payload['account_type']::text
            when payload['accountType']::text is not null then payload['accountType']::text
        end as account_type,
        payload,
        created_at,
        updated_at

    from {{ ref('stg_deel_public__employee_bank_info') }}
    where status = 'approved'
)

select *
from final
