import 'dart:math' as math;

/// Excel-like financial functions for accurate calculator implementation
class ExcelFunctions {
  /// Excel PMT function - calculates periodic payment for an annuity
  /// PMT(rate, nper, pv, [fv], [type])
  /// rate: interest rate per period
  /// nper: number of periods
  /// pv: present value (loan amount)
  /// fv: future value (optional, default 0)
  /// type: payment timing (0 = end of period, 1 = beginning, optional default 0)
  static double pmt(double rate, int nper, double pv, [double fv = 0, int type = 0]) {
    if (rate == 0) {
      return -(pv + fv) / nper;
    }
    
    double pvif = math.pow(1 + rate, nper).toDouble();
    double payment = rate / (pvif - 1) * -(pv * pvif + fv);
    
    if (type == 1) {
      payment = payment / (1 + rate);
    }
    
    return payment;
  }
  
  /// Excel FV function - calculates future value of an investment
  /// FV(rate, nper, pmt, [pv], [type])
  /// rate: interest rate per period
  /// nper: number of periods
  /// pmt: payment per period
  /// pv: present value (optional, default 0)
  /// type: payment timing (0 = end of period, 1 = beginning, optional default 0)
  static double fv(double rate, int nper, double pmt, [double pv = 0, int type = 0]) {
    if (rate == 0) {
      return -(pv + pmt * nper);
    }
    
    double pvif = math.pow(1 + rate, nper).toDouble();
    double fvPayments;
    
    if (type == 1) {
      fvPayments = pmt * (1 + rate) * (pvif - 1) / rate;
    } else {
      fvPayments = pmt * (pvif - 1) / rate;
    }
    
    return -(pv * pvif + fvPayments);
  }
  
  /// Excel PV function - calculates present value
  /// PV(rate, nper, pmt, [fv], [type])
  static double pv(double rate, int nper, double pmt, [double fv = 0, int type = 0]) {
    if (rate == 0) {
      return -(fv + pmt * nper);
    }
    
    double pvif = math.pow(1 + rate, nper).toDouble();
    double pvifa;
    
    if (type == 1) {
      pvifa = (1 + rate) * (pvif - 1) / rate;
    } else {
      pvifa = (pvif - 1) / rate;
    }
    
    return -(fv + pmt * pvifa) / pvif;
  }
  
  /// Calculate compound growth (like Excel's compound interest)
  static double compound(double principal, double rate, int periods) {
    return principal * math.pow(1 + rate, periods);
  }
  
  /// Calculate monthly rate from annual rate
  static double monthlyRate(double annualRate) {
    return annualRate / 12 / 100;
  }
  
  /// Calculate annual rate from monthly rate
  static double annualRate(double monthlyRate) {
    return monthlyRate * 12 * 100;
  }
}



