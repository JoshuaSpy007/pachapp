-- ============================================================================
-- OPTIONAL Reference Catalog Setup (Run manually ONLY when bootstrapping a
-- fresh local environment with initial Wards and Redemption Partners).
-- Contains NO fake households, NO fake users, NO fake pickups.
-- You can also create these dynamically via POST /api/v1/integration/wards
-- and POST /api/v1/integration/partners.
-- ============================================================================

INSERT INTO wards (code, name, local_body_name, district, plastic_limit_3m_kg, monthly_fee_amount, support_phone, support_email, office_hours, office_address)
VALUES
  ('MEP-W04', 'Ward 4', 'Meppadi Grama Panchayat', 'Wayanad', 4.00, 50.00, '+91 4936 282400', 'support.meppadi@pachapp.local', 'Mon-Sat, 9:30 AM - 5:00 PM', 'Meppadi Grama Panchayat Office, Meppadi, Wayanad, Kerala 673577');

INSERT INTO reward_partners (code, name, name_ml, subtitle, subtitle_ml, icon_key, category, min_tokens, max_tokens, voucher_validity_days, active, display_order)
VALUES
  ('KSEB', 'KSEB Electricity Bill', 'കെ.എസ്.ഇ.ബി വൈദ്യുതി ബിൽ', 'Apply discount on next bill', 'അടുത്ത ബില്ലിൽ കിഴിവ് നേടാം', 'bolt', 'UTILITY', 500, 10000, 7, TRUE, 1),
  ('SUPPLYCO', 'Supplyco Outlet', 'സപ്ലൈകോ ഔട്ട്ലെറ്റ്', 'Get voucher QR at checkout', 'ചെക്കൗട്ടിൽ വൗച്ചർ ക്യുആർ കാണിക്കാം', 'basket', 'GROCERY', 500, 10000, 7, TRUE, 2),
  ('RATION', 'Ration Shop / Gov Store', 'റേഷൻ കട / സർക്കാർ സ്റ്റോർ', 'Instant bill discount code', 'തൽക്ഷണ ബിൽ കിഴിവ് കോഡ്', 'store', 'GOV_STORE', 500, 10000, 7, TRUE, 3);
