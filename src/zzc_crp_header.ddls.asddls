@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View: Header'
@Metadata.allowExtensions: true


define root view entity ZZC_CRP_HEADER as projection on ZZI_CRP_HEADER
      association [0..*] to ZZC_CRP_GEN  as _General
        on $projection.ReqId = _General.ReqId
      association [0..*] to ZZC_CRP_SA as _SalesArea
        on $projection.ReqId = _SalesArea.ReqId
      association [0..*] to ZZC_CRP_FI   as _Finance
        on $projection.ReqId = _Finance.ReqId
{
    
    key ReqId,
        ReqType,
        Title,
        Description,
        Requester,
        SubmittedOn,
        Status,
        WfWiid,
        LastAction,
        DueDate,
        DecidedBy,
        DecidedOn,
        DecisionComments,
        BpNumber,
        CreatedBy,
        CreatedAt,
        
        BpType,
        BpTypeText,
        Grouping,
        CustomerRole,
        FirstName,
        LastName,
        Name1,
        Name2,
        Compliments,
        Sort1,
        Sort2,
        Street,
        HouseNum,
        City2,
        PostCode,
        City1,
        Country,
        CountryName,
        Region,
        RegionName,
        TimeZoneData,
        Taxjurcode,
        Langu,
        TelNumber,
        MobNumber,
        FaxNumber,
        Email,
        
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
        
        /* Associations */

        _Finance,
        _General,
        _SalesArea

}
