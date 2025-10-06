## int_treasury_account

{% docs int_treasury_account__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs int_treasury_account__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs int_treasury_account__financial_institution_id %}
Unique identifier for the instition the financial account is linked to
{% enddocs %}

{% docs int_treasury_account__treasury_legal_entity_id %}
Unique identifier for the LE the financial account is linked to
{% enddocs %}

{% docs int_treasury_account__currency_code %}
Unique identifier for the currecy of the account
{% enddocs %}

{% docs int_treasury_account__currency_name %}
Describes the currency name
{% enddocs %}

{% docs int_treasury_account__currency_type %}
Currency type, can be fiat or crypto
{% enddocs %}

{% docs int_treasury_account__iban %}
Unique identifier for the International Bank Account Number of the account
{% enddocs %}

{% docs int_treasury_account__account_use %}
Describes the internal use we give to the account:
    1.Collection
    2.Contractor
    3.EOR
    4.EOR Funding
    5.PSP
    6.Savings
{% enddocs %}

{% docs int_treasury_account__account_type %}
Describes the type of account:
            1.Cash assets
            2.Cash liability
            3.Money Market Account
            4.PSP Account
            5.Savings Account
{% enddocs %}

{% docs int_treasury_account__swift %}
Unique identifier for the swift transfer code
{% enddocs %}

{% docs int_treasury_account__account_number %}
Unique number for the Bank Account
{% enddocs %}

{% docs int_treasury_account__is_active %}
Flags if the account is currently active
{% enddocs %}

{% docs int_treasury_account__is_subledger_account %}
Subledger accounts are accounts with transactions that are not from deel (e.g. clients)
master_financial_account_id = 7383 or financial_institution_id = 2099
{% enddocs %}

{% docs int_treasury_account__routing_number %}
Unique identifier for the routing number
{% enddocs %}

{% docs int_treasury_account__name %}
Account internal name
{% enddocs %}

{% docs int_treasury_account__account_deel_group %}
Describes if financial account name is: roots, legalpad, zeitgold, capbase or deel 
{% enddocs %}

{% docs int_treasury_account__opening_date %}
Timestamp with the account opening date
{% enddocs %}

{% docs int_treasury_account__closing_date %}
Timestamp with the account closing date
{% enddocs %}

{% docs int_treasury_account__total_transactions %}
Number of transactions in each financial account
{% enddocs %}

{% docs int_treasury_account__total_transactions_before_opening_date %}
Number of transactions in each financial account before the opening date
{% enddocs %}

{% docs int_treasury_account__total_transactions_after_closing_date %}
Number of transactions in each financial account after the opening date
{% enddocs %}
