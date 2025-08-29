WITH validated_phones AS (
    SELECT
        i.spriden_pidm,
        CASE
            WHEN LENGTH(REGEXP_REPLACE(e.spremrg_phone_area || e.spremrg_phone_number, '[^0-9]', '')) = 11
                 AND SUBSTR(REGEXP_REPLACE(e.spremrg_phone_area || e.spremrg_phone_number, '[^0-9]', ''), 1, 1) = '1'
            THEN SUBSTR(REGEXP_REPLACE(e.spremrg_phone_area || e.spremrg_phone_number, '[^0-9]', ''), 2)
            ELSE REGEXP_REPLACE(e.spremrg_phone_area || e.spremrg_phone_number, '[^0-9]', '')
        END AS phone_number
    FROM spriden@edw_banner_link i
    JOIN sgbstdn@edw_banner_link g ON i.spriden_pidm = g.sgbstdn_pidm
        AND g.sgbstdn_term_code_eff = (
            SELECT MAX(gg.sgbstdn_term_code_eff)
            FROM sgbstdn@edw_banner_link gg
            WHERE g.sgbstdn_pidm = gg.sgbstdn_pidm
            AND gg.sgbstdn_term_code_eff <= '202508'
        )
    JOIN sgrchrt@edw_banner_link c ON i.spriden_pidm = c.sgrchrt_pidm
    JOIN spremrg@edw_banner_link e ON i.spriden_pidm = e.spremrg_pidm
    LEFT JOIN stvstyp@edw_banner_link stv ON g.sgbstdn_styp_code = stv.stvstyp_code
    WHERE
        c.sgrchrt_chrt_code = 'ENRTXT'
        AND i.spriden_change_ind IS NULL
        AND c.sgrchrt_active_ind IS NULL
        AND e.spremrg_relt_code = 'Z'
        AND e.spremrg_priority = '0'
        AND c.sgrchrt_active_ind IS NULL
        AND c.sgrchrt_term_code_eff = (
            SELECT MAX(c2.sgrchrt_term_code_eff)
            FROM sgrchrt@edw_banner_link c2
            WHERE c.sgrchrt_pidm = c2.sgrchrt_pidm
            AND c.sgrchrt_chrt_code = c2.sgrchrt_chrt_code
            AND c2.sgrchrt_term_code_eff <= '202508'
        )
        AND g.sgbstdn_levl_code IN ('US', 'UA')
        AND stv.stvstyp_next_status = 'C'
        AND g.sgbstdn_stst_code = 'AS'
)
SELECT
    c.term,
    k.pidm,
    c.whkey,
    vp.phone_number,
    d.email,
    m.gpa,
    s.sovttrm_astd_desc academic_standing
FROM edwprd.sdmcohortfr_us c
JOIN edwprd.edwkeys k ON c.whkey = k.whkey
JOIN edwprd.sdstudemog d ON c.whkey = d.whkey AND c.term = d.term
JOIN edwprd.sdstumain m ON c.term = m.term AND c.whkey = m.whkey AND m.census_type = d.census_type
JOIN sovttrm@edw_banner_link s ON s.sovttrm_pidm = k.pidm AND c.term = s.sovttrm_term_code
LEFT JOIN validated_phones vp ON k.pidm = vp.spriden_pidm
WHERE c.term = '202408'
AND m.census_type = 'P'
AND c.whkey NOT IN (
    SELECT r.whkey
    FROM edwprd.sdregcnts r
    WHERE r.term = '202508'
    AND r.census_type = 'C'
)
ORDER BY m.gpa;

SELECT *
FROM edwprd.sdmcohortfr_us c
WHERE c.term = '202408';

SELECT *
FROM edwprd.sdregcnts r
WHERE r.term = '202508'
AND r.census_type = 'C';

SELECT 
    k.whkey,
    s.sovttrm_astd_code, 
    s.sovttrm_astd_desc
FROM sovttrm@edw_banner_link s
JOIN edwprd.edwkeys k ON s.sovttrm_pidm = k.pidm
WHERE s.sovttrm_term_code = '202408';

SELECT *
FROM edwprd.sdstumain m;

SELECT *
FROM sovttrm@edw_banner_link s;

