{% macro generate_custom_payment_method_name() %}

case
    when p.provider = 'payoneer' and w.currency = 'BBD' then 'SWIFT Bank Transfer (not local)'
    -- e-wallet bank transfer
    when w.payment_method = 'bank_transfer'
            and p.provider = 'dlocal'
            and len(p.account_type) > 1
        then 'E-wallet Bank Transfer'
    when w.payment_method = 'bank_transfer'
            and p.provider = 'wise'
            and w.type in ('philippinesmobile', 'kenya_mobile', 'russiarapida', 'ghana_mobile', 'singapore_paynow',
                            'hong_kong_fps', 'malaysian_duitnow', 'indian_upi', 'indonesianmobile', 'australian_bpay')
        then 'E-wallet Bank Transfer'
    when w.payment_method = 'pix'
            and p.provider = 'dlocal'
        then 'E-wallet Bank Transfer'
    -- bank transfer slicing
    when w.payment_method = 'bank_transfer'
            and p.provider = 'jpmorgan'
            and (p.is_wire or p.payment_type = 'swift_code' or p.beneficiary_swift is not null)
        then 'SWIFT Bank Transfer'
    when w.payment_method = 'bank_transfer'
            and p.provider is null
            and p.payment_type = 'swift_code'
        then 'SWIFT Bank Transfer'
    when w.payment_method = 'bank_transfer'
            and p.payment_type = 'swift_code'
        then 'SWIFT Bank Transfer'
    when w.payment_method = 'bank_transfer'
            and p.provider = 'jpmorgan'
            and (not p.is_wire or p.payment_type = 'aba' or p.payment_method_aba is not null)
        then 'Local Bank Transfer'
    when w.payment_method = 'bank_transfer'
            and p.provider = 'wise'
            and (w.type is null or w.type not in ('philippinesmobile', 'kenya_mobile', 'russiarapida', 'ghana_mobile', 'singapore_paynow',
                                                'hong_kong_fps', 'malaysian_duitnow', 'indian_upi', 'indonesianmobile', 'australian_bpay'))
        then 'Local Bank Transfer'
    when w.payment_method = 'bank_transfer'
            and p.provider = 'dlocal'
            and (p.account_type is null or len(p.account_type) = 1)
        then 'Local Bank Transfer'
    when w.payment_method = 'bank_transfer' and p.provider = 'revolut' then 'Local Bank Transfer'
    when w.payment_method = 'bank_transfer' and p.provider = 'bts' then 'Local Bank Transfer'
    when w.payment_method = 'bank_transfer' and p.provider = 'payoneer' then 'Local Bank Transfer'
    when w.payment_method = 'bank_transfer' and p.provider = 'paysend' then 'Local Bank Transfer'
    when w.payment_method = 'bank_transfer' and p.provider = 'rapyd' then 'Local Bank Transfer'
    when w.payment_method = 'bank_transfer' and p.provider is null then 'Local Bank Transfer'
    -- wallet transfers
    when w.payment_method in ('transferwise', 'revolut', 'payoneer', 'pay_pal', 'astropay', 'dolarapp') then 'Wallet Transfer'
    -- crypto transfers
    when w.payment_method in ('binance', 'coinbase', 'eth', 'bvnk') then 'Crypto Transfer'
    -- instant card transfers
    when w.payment_method = 'instant_card_transfer' then 'Instant Card Transfer'
    else w.payment_method
end
{% endmacro %}
