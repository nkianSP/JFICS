public class JFICSClaimWrapper {

    public List<Settlements> settlements;
    
    public class Settlements {
        public AgencyDetails agency;
        public ClaimDetails claim;
        public List<ClaimantDetails> claimants;
    }
  
    public class ClaimDetails {
        public String fcs_stateinvolvedname;
        public String fcs_typeofaction;
        public Decimal fcs_totalamount;
        public String fcs_citationcode;
        public String fcs_docketnumber;
        public String fcs_jurisdiction;
        public String fcs_brief_description;
        public String fcs_caseisunderseal;
        public String fcs_governmentpursuedunsuccessfulappeal;
        public String fcs_thisisastructuredsettlement;
        public String fcs_casename;
        public String fcs_batchnumber;
        public String fcs_claimnumber;
    }

    public class AgencyDetails {
        public String fcs_contactpersonphonenumber;
        public String fcs_emailcontactperson;
        public String fcs_contactpersonsuffix;
        public String fcs_contactpersonlastname;
        public String fcs_contactpersonmiddleinitial;
        public String fcs_contactpersonfirstname;
        public String fcs_submittingagencyofficialphonenumber;
        public String fcs_submittingagencyofficialtitle;
        public String fcs_submittingagencyofficialname;
        public String fcs_agencytypereimbursing;
        public String fcs_agencytyperesponsible;
        public String fcs_agencytypesubmitting;
        public String fcs_agencyfilenumber;
        public String fcs_agencyname;
    }

    public class ClaimantDetails {
        public String fcs_country;
        public String fcs_zipcode;
        public String fcs_state;
        public String fcs_city;
        public String fcs_street2;
        public String fcs_street1;
        public String fcs_suffix;
        public String fcs_lastname;
        public String fcs_middleinitial;
        public String fcs_firstname;
        public String fcs_companyname;
        public String fcs_ein;
        public String fcs_ssn;
        public String fcs_deceased;
        public String fcs_minor;
        public String fcs_nonuscitizenverified;
        public String fcs_nonuscitizen;
        public String fcs_partyentitledtopayment;
        public String fcs_payee;
        public String fcs_typeofclaimant;
        public PaymentDetails payment;
    }
    public class PaymentDetails {
        public String fcs_comments;
        public Decimal fcs_totalamount;
        public String fcs_interestenddate;
        public String fcs_intereststartdate;
        public Decimal fcs_interestrate;
        public String fcs_interestcitationcode;
        public Decimal fcs_interestamount;
        public String fcs_costscitationcode;
        public Decimal fcs_costsamount;
        public String fcs_attorneysfeescitationcode;
        public Decimal fcs_attorneysfeesamount;
        public String fcs_principalcitationcode;
        public Decimal fcs_principalamount;
        public String fcs_ipacagencylocationcode;
        public String fcs_ipacagencyname;
        public String fcs_checkcountry;
        public String fcs_checkzip;
        public String fcs_checkstate;
        public String fcs_checkcity;
        public String fcs_checkaddressline4;
        public String fcs_checkaddressline3;
        public String fcs_checkaddressline2;
        public String fcs_checkaddressline1;
        public String fcs_checkpayee2name;
        public String fcs_checkpayee1name;
        public String fcs_checkwaiverreason;
        public String fcs_foreigneftbankcountry;
        public String fcs_foreigneftbankdetails;
        public String fcs_foreigneftbankaddressline3;
        public String fcs_foreigneftbankaddressline2;
        public String fcs_foreigneftbankaddressline1;
        public String fcs_foreigneftswiftcode;
        public String fcs_foreigneftbankname;
        public String fcs_foreigneftrecepientaddressline3;
        public String fcs_foreigneftrecepientaddressline2;
        public String fcs_foreigneftrecepientaddressline1;
        public String fcs_financialinstitutioncountry;
        public String fcs_financialinstitutionstate;
        public String fcs_financialinstitutioncity;
        public String fcs_financialinstitutionname;
        public String fcs_accountypename;
        public String fcs_abaroutingnumber;
        public String fcs_foreigneftaccountnumber;
        public String fcs_accountnumber;
        public String fcs_accountname;
        public String fcs_payeename;
        public String fcs_ssn;
        public String fcs_ein;
        public String fcs_paymenttypename;    
    }
}