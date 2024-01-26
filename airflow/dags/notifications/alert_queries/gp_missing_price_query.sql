SELECT 
    le.id,
    le.name,
    funding_fee,
    off_cycle_fee_flat,
    off_cycle_fee_per_employee,
    global_rerun_fee_flat,
    reports_fee_per_hour,
    treasury_fee
FROM raw.deel_public.pricing_gp pgp
JOIN raw.deel_public.pricing_applied pa ON pa.pricing_id = pgp.pricing_id
JOIN raw.deel_public.legalentities le ON pa.legal_entity_id = le.id
WHERE (
    funding_fee IS NULL 
    OR off_cycle_fee_per_employee IS NULL 
    OR off_cycle_fee_flat IS NULL 
    OR global_rerun_fee_flat IS NULL 
    OR reports_fee_per_hour IS NULL 
    OR treasury_fee IS NULL
)