{% macro payment_method_mapping(payment_method) %}

case when {{ payment_method }} in (
            'stripe_ach',
            'stripe_card',
            'stripe_sepa_debit',
            'brex',
            'go_cardless',
            'stripe_bacs_debit',
            'go_cardless_becs',
            'client_balance',
            'internal',
            'fee_credits',
            'bt_card',
            'adyen_card',
            'alviere_ach',
            'ach',
            'eor_funding_balance'
        ) then 'pull'
        when {{payment_method}} in (
            'bank_transfer',
            'transferwise',
            'mercury_wire',
            'coinbase',
            'pay_pal',
            'bt_pay_pal'
        ) then 'push' end

{% endmacro %}