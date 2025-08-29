SELECT
    i.spriden_id AS panther_id,
    i.spriden_pidm AS pidm,
    CASE
        WHEN LENGTH(REGEXP_REPLACE(e.spremrg_phone_area || e.spremrg_phone_number, '[^0-9]', '')) = 11
             AND SUBSTR(REGEXP_REPLACE(e.spremrg_phone_area || e.spremrg_phone_number, '[^0-9]', ''), 1, 1) = '1'
        THEN SUBSTR(REGEXP_REPLACE(e.spremrg_phone_area || e.spremrg_phone_number, '[^0-9]', ''), 2)
        ELSE REGEXP_REPLACE(e.spremrg_phone_area || e.spremrg_phone_number, '[^0-9]', '')
    END AS phone_number
    
FROM
    spriden i
JOIN 
    sgbstdn g ON i.spriden_pidm = g.sgbstdn_pidm
    AND g.sgbstdn_term_code_eff = (
        SELECT MAX(gg.sgbstdn_term_code_eff)
        FROM sgbstdn gg
        WHERE g.sgbstdn_pidm = gg.sgbstdn_pidm
        AND gg.sgbstdn_term_code_eff <= '202508'
    )
JOIN 
    sgrchrt c ON i.spriden_pidm = c.sgrchrt_pidm
JOIN 
    spremrg e ON i.spriden_pidm = e.spremrg_pidm
LEFT JOIN 
    stvstyp stv ON g.sgbstdn_styp_code = stv.stvstyp_code
WHERE
    c.sgrchrt_chrt_code = 'ENRTXT'
    AND i.spriden_change_ind IS NULL
    AND c.sgrchrt_active_ind IS NULL
    AND e.spremrg_relt_code = 'Z'
    AND e.spremrg_priority = '0'
    AND c.sgrchrt_active_ind IS NULL
    AND c.sgrchrt_term_code_eff = (
        SELECT MAX(c2.sgrchrt_term_code_eff)
        FROM sgrchrt c2
        WHERE c.sgrchrt_pidm = c2.sgrchrt_pidm
        AND c.sgrchrt_chrt_code = c2.sgrchrt_chrt_code
        AND c2.sgrchrt_term_code_eff <= '202508'
    )
    AND g.sgbstdn_levl_code IN ('US', 'UA')
    AND stv.stvstyp_next_status = 'C'
    AND g.sgbstdn_stst_code = 'AS'