import configparser
import snowflake.connector
from pathlib import Path
from termcolor import colored

data_folder = Path(__file__).parents[2]

config = configparser.ConfigParser()
config.read(data_folder / 'snowflake_user.ini')

key_path = config.get('user', 'keypath')
user = config.get('user', 'user')
sf_account = config.get('user', 'account')
db = config.get('user', 'db')

tbls_keys = {
    'ACCOUNTING_INTEGRATIONS_SNAPSHOT': 'ACCOUNTING_INTEGRATION_ID',
    'ACCOUNTING_VENDORS_SNAPSHOT': 'VENDOR_ID',
    'CARDS_SNAPSHOT': 'CARD_ID',
    'CARD_BALANCE_SNAPSHOT': 'CARD_BALANCE_ID',
    'CARD_FEES_SNAPSHOT': 'FEE_ID',
    'CARD_TRANSACTIONS_SNAPSHOT': 'CARD_TRANSACTION_ID',
    'CARD_USER_SNAPSHOT': 'CARD_USER_ID',
    'HR_EMPLOYEE_MAPPINGS_SNAPSHOT': 'EMPLOYEE_MAPPING_ID',
    'HR_INTEGRATIONS_SNAPSHOT': 'HR_INTEGRATION_ID',
    'CREDIT_CARD_SNAPSHOT': 'CARD_TRANSACTION_ID',
    'PAYMENT_METHOD_SNAPSHOT': 'METHOD_ID',
    'PAYMENT_RFIS_SNAPSHOT': 'RFI_ID',
    'PAYMENT_SNAPSHOT': 'PAYMENT_ID',
    'ADVANCES_SNAPSHOT': 'ADVANCE_ID',
    'AUTOMATION_RULES_SNAPSHOT': 'AUTOMATION_RULE_ID',
    'CONTRACTOR_FILES_SNAPSHOT': 'CONTRACTOR_FILE_ID',
    'CONTRACT_FILES_SNAPSHOT': 'CONTRACT_FILE_ID',
    'CONTRACT_REQUIREMENTS_SNAPSHOT': 'CONTRACT_REQUIREMENT_ID',
    'CONTRACT_SNAPSHOT': 'CONTRACT_ID',
    'CUSTOM_DATA_REPORTS_SNAPSHOT': 'CUSTOM_DATA_REPORTS_ID',
    'CUSTOM_FIELDS_SNAPSHOT': 'CUSTOM_FIELD_ID',
    'EMPLOYEE_BANK_INFO_SNAPSHOT': 'EMPLOYEE_BANK_INFO_ID',
    'EMPLOYEE_ONBOARDING_STEPS_SNAPSHOT': 'ONBOARDING_STEP_ID',
    'EOR_CONTRACT_SNAPSHOT': 'EOR_CONTRACT_ID',
    'EOR_DEPOSITS_SNAPSHOT': 'DEPOSIT_ID',
    'EOR_DEPOSIT_ACCRUALS_SNAPSHOT': 'DEPOSIT_ACCRUAL_ID',
    'EOR_DEPOSIT_REFUNDS_SNAPSHOT': 'DEPOSIT_REFUND_ID',
    'EOR_PAYROLLS_SNAPSHOT': 'PAYROLL_ID',
    'EOR_PAYSLIPS_SNAPSHOT': 'PAYSLIP_ID',
    'EOR_SNAPSHOT': 'EOR_ID',
    'EOR_SOW_SNAPSHOT': 'EOR_SOW_ID',
    'EOR_TAX_SNAPSHOT': 'EOR_TAX_DATA_ID',
    'EQUITIES_SNAPSHOT': 'EQUITY_ID',
    'GUARANTEES_SNAPSHOT': 'GUARANTEES_ID',
    'HEALTH_PLANS_SNAPSHOT': 'HEALTH_PLAN_ID',
    'HEALTH_PROVIDERS_SNAPSHOT': 'HEALTH_PROVIDER_ID',
    'HOURLY_REPORT_SNAPSHOT': 'HOURLY_REPORT_ID',
    'INVOICES_SNAPSHOT': 'INVOICE_ID',
    'LEGAL_ENTITIES_SNAPSHOT': 'LEGAL_ENTITY_ID',
    'ORGANIZATIONS_SNAPSHOT': 'ORGANIZATION_ID',
    'PAYMENT_CYCLE_SNAPSHOT': 'PAYMENT_CYCLE_ID',
    'PROFILE_SNAPSHOT': 'PROFILE_ID',
    'PROOF_OF_ADDRESS_VERIFICATIONS_SNAPSHOT': 'POA_VERIFICATION_ID',
    'REPAYMENTS_SNAPSHOT': 'REPAYMENT_ID',
    'SALESFORCE_ACCOUNTS_SNAPSHOT': 'ORGANIZATION_ID',
    'SCREENINGS_SNAPSHOT': 'SCREENING_ID',
    'SENIORITY_SNAPSHOT': 'SENIORITY_ID',
    'TEAMS_SNAPSHOT': 'TEAM_ID',
    'TEAM_PROFILE_SNAPSHOT': 'TEAM_PROFILE_ID',
    'TRANSACTIONS_SNAPSHOT': 'TRANSACTION_ID',
    'USER_SNAPSHOT': 'USER_ID',
    'WITHDRAWAL_SNAPSHOT': 'WITHDRAWAL_ID',
    'WITHDRAW_METHOD_SNAPSHOT': 'WITHDRAW_METHOD_ID',
    'CONTRACT_FILES_SNAPSHOT': 'CONTRACT_ID, CONTRACT_REQUIREMENT_ID',
    'CONTRACTOR_FILES_SNAPSHOT': 'PROFILE_ID, REQUIREMENT_ID',
    'TEAM_PROFILE_SNAPSHOT': 'PROFILE_ID, TEAM_ID',
    'ACCOUNTING_BILLS_SNAPSHOT': 'ACCOUNTING_BILL_ID',
    'EOR_PAYROLL_HOURLY_REPORT_SNAPSHOT': 'PAYROLL_ID, HOURLY_REPORT_ID',
    'ORGANIZATION_PROFILE_SNAPSHOT': 'ORGANIZATION_PROFILE_ID',
    'INVOICES_PAYMENT_CYCLES_SNAPSHOT': 'INVOICE_ID, PAYMENT_CYCLE_ID',
    'WORK_STATEMENTS_SNAPSHOT': 'WORK_STATEMENT_ID',
    'TEAM_KPIS_SNAPSHOT': 'KPI_ID',
    'PAYMENT_RFIS_SNAPSHOT': 'RFI_ID',
}


con = snowflake.connector.connect(
    authenticator="externalbrowser",
    user=user,
    account=sf_account,
    database=db,
)


def get_tables():
    qry = """
    select table_schema, table_name
    from information_schema.tables
    where table_schema like 'DEEL_%' and table_name like '%_SNAPSHOT'
    """
    tbls = {}
    results = con.cursor().execute(qry).fetchall()
    print(f'Processing {len(results)} tables')
    for r in results:
        if r[0] not in tbls:
            tbls[r[0]] = []

        tbls[r[0]].append(r[1])
    return tbls

    
def get_dups():
    schema_tbls = get_tables()

    dup_query = """
        select 1
        from {schema}.{table}
        where dbt_valid_to is null
        group by {pk}
        having count(*) > 1
        limit 1;
    """

    missing_pk, has_dups = [], []

    for schema, tables in schema_tbls.items():
        for table in tables:
            print(f'Checking table {schema}.{table}')

            if table not in tbls_keys:
                missing_pk.append(colored(f'\n*********** Missing PK: {schema}.{table} ***********\n', 'yellow'))
                continue

            pk = tbls_keys[table]

            resuls = con.cursor().execute(
                dup_query.format(
                    schema=schema,
                    table=table,
                    pk=pk
                )
            ).fetchall()

            if resuls:
                has_dups.append(colored(f'\n*********** Dups found in {schema}.{table} ***********\n', 'red'))

    if has_dups:
        print('\n'.join(has_dups))

    if missing_pk:
        print('\n'.join(missing_pk))


if __name__ == '__main__':
    get_dups()