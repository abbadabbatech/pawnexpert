
class AamvaParser {
  // A simple parser for AAMVA PDF417 barcode data from US ID/DL
  // This extracts common fields like first name, last name, address, etc.

  static Map<String, String> parse(String data) {
    final result = <String, String>{};
    
    // Header check
    if (!data.contains('ANSI ')) {
       // Not a standard AAMVA header, try naive parsing?
       // return {};
    }

    // Common AAMVA codes
    // DAC: First Name
    // DCS: Last Name
    // DAD: Middle Name
    // DAG: Address
    // DAI: City
    // DAJ: State
    // DAK: Zip
    // DBB: Date of Birth (MMDDYYYY or YYYYMMDD)
    // DAQ: ID Number
    // DAU: Height
    // DAW: Weight
    // DBC: Sex (1=M, 2=F)
    
    // We start searching after the header. The data is usually separated by LF or CR.
    final lines = data.split(RegExp(r'[\n\r]'));
    
    for (final line in lines) {
        // Some codes might be inline, e.g. ...DCSNAME...DACNAME...
        // But typically the subfile structure is:
        // [subfile type][offset][length]...
        // Data elements start with the 3-letter code.
        
        // Naive regex to find codes followed by everything until the next code or end of line.
        // Actually simplest is to regex for specific codes.
    }
    
    // Better Regex Approach on the WHOLE string to allow multiline matches
    
    result['firstName'] = _extract(data, 'DAC');
    result['lastName'] = _extract(data, 'DCS');
    result['firstName'] = result['firstName']!.isEmpty ? _extract(data, 'DCT') : result['firstName']!; // Fallback

    result['address'] = _extract(data, 'DAG');
    result['city'] = _extract(data, 'DAI');
    result['state'] = _extract(data, 'DAJ');
    result['zip'] = _extract(data, 'DAK');
    
    result['idNumber'] = _extract(data, 'DAQ');
    
    // DOB
    String dobRaw = _extract(data, 'DBB');
    if (dobRaw.length == 8) {
       // Typically MMDDYYYY or YYYYMMDD. 
       // Start date for DL is usually MMDDYYYY in older ones, but YYYYMMDD in newer (2016+).
       // Actually most modern AAMVA is YYYYMMDD? Or MMDDYYYY.
       // It varies by version. 
       // Quick Heuristic: If first 4 chars > 1900, it's YYYY.
       // Else if last 4 > 1900, it's YYYY at end.
       int? first4 = int.tryParse(dobRaw.substring(0, 4));
       if (first4 != null && first4 > 1900) {
          // YYYYMMDD -> YYYY-MM-DD
          result['dob'] = '${dobRaw.substring(0,4)}-${dobRaw.substring(4,6)}-${dobRaw.substring(6,8)}';
       } else {
          // MMDDYYYY -> YYYY-MM-DD
          result['dob'] = '${dobRaw.substring(4,8)}-${dobRaw.substring(0,2)}-${dobRaw.substring(2,4)}';
       }
    }

    result['height'] = _extract(data, 'DAU'); // e.g. 069 in inches or 509 for 5'09"
    result['weight'] = _extract(data, 'DAW'); // lbs
    
    return result;
  }

  static String _extract(String data, String code) {
    // Look for code, capture until next code or newline. 
    // Codes are 3 uppercase letters.
    // Try to find Code then chars until newline or another 3-letter uppercase code.
    // This is tricky without a strict parser, but let's try a simpler split.
    
    int index = data.indexOf(code);
    if (index == -1) return '';
    
    // Start of value
    String tail = data.substring(index + code.length);
    
    // Find end: newline or new code
    // AAMVA uses Line Feed as terminator for some fields, or it just flows.
    // Often it is Code + Data + Terminator.
    // Let's grab until newline first.
    int nextNewline = tail.indexOf(RegExp(r'[\n\r]'));
    if (nextNewline == -1) nextNewline = tail.length;
    
    String value = tail.substring(0, nextNewline).trim();
    return value;
  }
}
