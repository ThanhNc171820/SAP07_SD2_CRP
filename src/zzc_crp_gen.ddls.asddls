@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View: General'
@Metadata.allowExtensions: true
define view entity ZZC_CRP_GEN as projection on ZZI_CRP_GEN
 
{
    key ReqId,
        Status,
        BpType,
        Grouping,
        CustomerRole,
        Title,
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
        Time,
        Taxjurcode,
        Langu,
        TelNumber,
        MobNumber,
        FaxNumber,
        Email,
        AddrValidFrom,
        CreatedAt,
        CreatedBy,
        ChangedBy,
        ChangedAt,
        /* Associations */
        _Header
}
