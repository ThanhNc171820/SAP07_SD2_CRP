
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View: Sale'
@Metadata.allowExtensions: true
define view entity ZZC_CRP_SA as projection on ZZI_CRP_SA
{
    key ReqId,
    key Vkorg,
    key Vtweg,
    key Spart,
        Status,
        Bzirk,
        Kdgrp,
        Vkbur,
        Awahr,
        Waers,
        Kalks,
        Lprio,
        Vwerk,
        Vsbed,
        Kztlf,
        Inco1,
        Inco2L,
        Ktgrd,
        //Aland,
        //Tatyp,
        //Taxkd,
        CreatedBy,
        CreatedAt,
        ChangedBy,
        ChangedAt,
        // Orders
        SaVkorg,
        SaVkorgText,
        SaVtweg,
        SaVtwegText,
        SaSpart,
        SaSpartText,
        SaBzirk,
        SaBzirkText,
        SaKdgrp,
        SaKdgrpText,
        SaVkbur,
        SaVkburText,
        SaAwahr,
        SaWaers,
        SaWaersText,
        SaKalks,
        // SaKalksText,
        SaKtgrd,
        
        // Shipping
        SaLprio,
        SaLprioText,
        SaVwerk,
        SaVwerkText,
        SaVsbed,
        SaVsbedText,
        SaKztlf,
        
        // Billing
        SaInco1,
        SaInco1Text,
        SaInco2L,
        _Header
}

