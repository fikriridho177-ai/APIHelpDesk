using System.Globalization;
using AuthUtility.Application.DTOs.Sensus;
using AuthUtility.Domain.Entities;

namespace AuthUtility.Api.Sensus;

public record SensusPersilContext(string? StatusLahan,string? FaseTanaman,decimal? LuasHa,int? JumlahPokokPersil,string? BulanTanam,int? JumlahJalur,int? PohonMatiPetir,int? PohonMatiHpt,int? PohonMatiLain,string? Pengendalian,string? MusuhAlami,string? Cuaca);

public static class SensusBusinessContext
{
    private static readonly IReadOnlyDictionary<string, string[]> LandCodes = new Dictionary<string, string[]>
    {
        ["ORGANIK"] = ["ORGANIK", "O", "ORG", "ORGANIC"],
        ["NON_ORGANIK"] = ["NON_ORGANIK", "N", "NON", "NON_ORG", "NONORG", "NONORGANIK", "NON_ORGANIC"],
        ["RAA"] = ["RAA", "R", "RA", "RNA", "RAINFOREST_ALLIANCE"],
    };

    public static string[] LandAliases(string normalized) =>
        LandCodes.TryGetValue(normalized, out var aliases) ? aliases : [normalized];

    public static string? NormalizeLand(string? value)
    {
        if (string.IsNullOrWhiteSpace(value)) return null;
        var key = value.Trim().ToUpperInvariant().Replace('-', '_').Replace(' ', '_');
        foreach (var (status, aliases) in LandCodes)
            if (aliases.Contains(key)) return status;
        return key;
    }

    public static string? NormalizeKnownLand(string? value)
    {
        var normalized = NormalizeLand(value);
        return normalized is "ORGANIK" or "NON_ORGANIK" or "RAA" ? normalized : null;
    }

    public static SensusPersilContext FromPersil(IReadOnlyDictionary<string,object?> source)
    {
        var row=new Dictionary<string,object?>(source,StringComparer.OrdinalIgnoreCase);
        object? Raw(params string[] keys)=>keys.Select(k=>row.GetValueOrDefault(k)).FirstOrDefault(v=>v!=null && v!=DBNull.Value && !string.IsNullOrWhiteSpace(Convert.ToString(v,CultureInfo.InvariantCulture)));
        string? Text(params string[] keys)=>Convert.ToString(Raw(keys),CultureInfo.InvariantCulture)?.Trim() is {Length:>0} s?s:null;
        decimal? ParseNumber(object? raw) =>
            decimal.TryParse(Convert.ToString(raw,CultureInfo.InvariantCulture)?.Replace(',','.'),NumberStyles.Float,CultureInfo.InvariantCulture,out var n)&&n>=0?n:null;
        decimal? Number(params string[] keys)
        {
            foreach (var key in keys)
                if (ParseNumber(row.GetValueOrDefault(key)) is { } number)
                    return number;
            return null;
        }

        var areaColumns = new[] { "LuasHa", "Luas", "LuasNetto", "LuasTanam", "LuasLahanKelapa", "HA", "LuasLahan" };
        var areas = areaColumns.Select(key => ParseNumber(row.GetValueOrDefault(key))).ToArray();
        var luasHa = areas.FirstOrDefault(area => area > 0) ?? areas.FirstOrDefault(area => area.HasValue);
        // JenisLahan MyPAD bukan status organik (isinya kode Monocrop/Intercrop seperti M/P1/P2).
        var status=NormalizeKnownLand(Text("StatusLahan","StatusOrganik","OrganicStatus","KodeStatusLahan"));
        if(status==null && Raw("IsOrganic","IsOrganik","Organik") is { } organic)
        {
            var s=Convert.ToString(organic,CultureInfo.InvariantCulture)?.ToLowerInvariant();
            status=s is "true" or "1" or "ya"?"ORGANIK":s is "false" or "0" or "tidak"?"NON_ORGANIK":NormalizeKnownLand(s);
        }
        var phase=Text("FaseTanaman","StatusTanaman","TM_TBM","StatusTM","Tanaman")?.ToUpperInvariant();
        if(phase is not ("TM" or "TBM"))phase=null;
        var population=Number("JumlahPokok","JumlahPohon","Populasi","JlhPohon","JmlPohon","JumlahPohonKelapa","JumlahTanaman","SisaTanaman");
        var rawPlant=Raw("BulanTanam","TanggalTanam","TglTanam","BlnTanam","TglTanamKelapa");
        var planting=rawPlant is DateTime date?date.ToString("yyyy-MM"):Convert.ToString(rawPlant,CultureInfo.InvariantCulture)?.Trim();
        var jalur=Number("Jumlah_Jalur","JumlahJalur","Jalur");
        var matiPetir=Number("PohonMatiPetir","MatiPetir","PohonMatiPetir","JumlahMatiPetir");
        var matiHpt=Number("PohonMatiHPT","PohonMatiHpt","MatiHPT","MatiHpt","JumlahMatiHPT");
        var matiLain=Number("PohonMatiLain","MatiLain","PohonMatiLainnya","JumlahMatiLain");
        var pengendalian=Text("Pengendalian","PengendalianDilakukan","TindakanPengendalian","ControlAction");
        var musuhAlami=Text("MusuhAlami","NaturalEnemy","MusuhAlamiDitemukan");
        var cuaca=Text("Cuaca","WeatherCondition","KondisiCuaca");
        return new(status,phase,luasHa,population is >=0 and <=int.MaxValue && population==decimal.Truncate(population.Value)?(int)population.Value:null,planting,jalur is >=0 and <=int.MaxValue && jalur==decimal.Truncate(jalur.Value)?(int)jalur.Value:null,
            matiPetir is >=0 and <=int.MaxValue && matiPetir==decimal.Truncate(matiPetir.Value)?(int)matiPetir.Value:null,
            matiHpt is >=0 and <=int.MaxValue && matiHpt==decimal.Truncate(matiHpt.Value)?(int)matiHpt.Value:null,
            matiLain is >=0 and <=int.MaxValue && matiLain==decimal.Truncate(matiLain.Value)?(int)matiLain.Value:null,
            pengendalian,musuhAlami,cuaca);
    }

    public static string Form(SnsBusinessInput? input,SnsHeader? existing=null)=>(input?.JenisForm??existing?.JenisForm??"FORM1").Trim().ToUpperInvariant();
    public static bool ParameterFor(SnsParameter p,string form)=>p.Active && (p.FormScope=="ALL" || p.FormScope==form);
    public static string? Validate(SnsBusinessInput? input,SnsJenis jenis,string form)
    {
        if(form is not ("FORM1" or "FORM2") || form=="FORM2"&&!jenis.Form2Enabled)return "Jenis form tidak diizinkan untuk HPT ini.";
        if(input==null)return null;
        if(input.LuasHa<0 || input.JumlahPokokPersil<0 || input.JumlahJalur<0 || input.PohonMatiPetir<0 || input.PohonMatiHpt<0 || input.PohonMatiLain<0)return "Luas dan jumlah pengamatan tidak boleh negatif.";
        if(input.LuasHa>99999999999999.9999m || input.LuasHa.HasValue&&decimal.Round(input.LuasHa.Value,4)!=input.LuasHa)return "Luas maksimal 14 digit dan 4 angka desimal.";
        if(input.StatusLahan?.Length>50 || input.FaseTanaman?.Length>10 || input.BulanTanam?.Length>40 || input.Pengendalian?.Length>2000 || input.MusuhAlami?.Length>500 || input.Cuaca?.Length>50)return "Konteks sensus terlalu panjang.";
        if(!string.IsNullOrWhiteSpace(input.StatusLahan) && NormalizeKnownLand(input.StatusLahan)==null)return "Status lahan harus Organik, Non Organik, atau RAA.";
        if(!string.IsNullOrWhiteSpace(input.FaseTanaman) && input.FaseTanaman.Trim().ToUpperInvariant() is not ("TM" or "TBM"))return "Fase tanaman harus TM atau TBM.";
        return null;
    }

    public static void Apply(SnsHeader header,SnsBusinessInput? input,SensusPersilContext? master)
    {
        header.JenisForm=Form(input,header);
        var enteredLand = NormalizeKnownLand(input?.StatusLahan);
        var masterLand = NormalizeKnownLand(master?.StatusLahan);
        if (enteredLand != null)
        {
            header.StatusLahan = enteredLand;
            header.StatusLahanSumber = enteredLand == masterLand ? "PERSIL" : "MANUAL";
        }
        else if (masterLand != null && (input != null || string.IsNullOrWhiteSpace(header.StatusLahan)))
        {
            header.StatusLahan = masterLand;
            header.StatusLahanSumber = "PERSIL";
        }
        else if (input != null)
        {
            header.StatusLahan = null;
            header.StatusLahanSumber = null;
        }

        header.FaseTanaman = input?.FaseTanaman?.Trim().ToUpperInvariant() ?? (input == null ? header.FaseTanaman ?? master?.FaseTanaman : master?.FaseTanaman);
        header.LuasHa = input?.LuasHa ?? (input == null ? header.LuasHa ?? master?.LuasHa : master?.LuasHa);
        header.JumlahPokokPersil = input?.JumlahPokokPersil ?? (input == null ? header.JumlahPokokPersil ?? master?.JumlahPokokPersil : master?.JumlahPokokPersil);
        header.BulanTanam = input?.BulanTanam?.Trim() ?? (input == null ? header.BulanTanam ?? master?.BulanTanam : master?.BulanTanam);
        header.JumlahJalur=input==null?header.JumlahJalur??master?.JumlahJalur:input.JumlahJalur;
        header.PohonMatiPetir=input==null?header.PohonMatiPetir??master?.PohonMatiPetir:input.PohonMatiPetir;
        header.PohonMatiHpt=input==null?header.PohonMatiHpt??master?.PohonMatiHpt:input.PohonMatiHpt;
        header.PohonMatiLain=input==null?header.PohonMatiLain??master?.PohonMatiLain:input.PohonMatiLain;
        header.Pengendalian=input==null?header.Pengendalian??master?.Pengendalian:input.Pengendalian?.Trim();
        header.MusuhAlami=input==null?header.MusuhAlami??master?.MusuhAlami:input.MusuhAlami?.Trim();
        header.Cuaca=input==null?header.Cuaca??master?.Cuaca:input.Cuaca?.Trim();
    }

    public static SnsBusinessContextDto Dto(SnsHeader h)=>new(h.JenisForm,h.StatusLahan,h.StatusLahanSumber,h.FaseTanaman,h.LuasHa,h.JumlahPokokPersil,h.BulanTanam,h.JumlahJalur,
        h.PohonMatiPetir,h.PohonMatiHpt,h.PohonMatiLain,h.Pengendalian,h.MusuhAlami,h.Cuaca);
}

public partial class PersilReader
{
    private static Persil ForSensus(Persil p)=>p with{Sensus=SensusBusinessContext.FromPersil(p.Detail??new()),Detail=null};
    internal static bool UsesRnaKelapaMaster(Source source) =>
        CompanySources.ContainsKey(source.Key) && source.Komoditas == "KELAPA";

    private Task<List<Persil>> QueryRnaKelapaMasterAsync(Source source, string? wilayah = null, string? id = null) =>
        QueryCompanyPersilsAsync(source, row =>
        {
            var record = MapCompanyPersil(source, row, withDetail: true);
            var code = Text(row.GetValueOrDefault("KodePersil"));
            return ForSensus(record with { Kode = code, PersilKode = code });
        }, region: wilayah, id: id, limit: id == null ? null : 1, rnaKelapaMaster: true, activeOnly: true);

    public async Task<List<Persil>> ListSensusAsync(Source source, string? wilayah = null)
    {
        if (UsesRnaKelapaMaster(source)) return await QueryRnaKelapaMasterAsync(source, wilayah);
        if (CompanySources.ContainsKey(source.Key))
            return await QueryCompanyPersilsAsync(source, row => ForSensus(MapCompanyPersil(source, row, withDetail: true)),
                region: wilayah, activeOnly: true);
        return (await ListAsync(source, wilayah, withDetail: true)).Select(ForSensus).ToList();
    }

    public async Task<Persil?> FindSensusAsync(Source source, string id)
    {
        if (UsesRnaKelapaMaster(source))
        {
            return (await QueryRnaKelapaMasterAsync(source, id: id)).FirstOrDefault();
        }
        if (CompanySources.ContainsKey(source.Key))
        {
            return (await QueryCompanyPersilsAsync(source,
                row => ForSensus(MapCompanyPersil(source, row, withDetail: true)), id: id, limit: 1, activeOnly: true)).FirstOrDefault();
        }

        var persil = source.ConnectionName != null
            ? await FindCompanyPersilAsync(source, id, withDetail: true)
            : (await QueryPersil(source, "TOP (1)", "NotActive = 0 AND CAST(PersilID AS varchar(100)) = @persilId",
                new() { ["@persilId"] = id.Trim() }, true)).FirstOrDefault();
        return persil == null ? null : ForSensus(persil);
    }
}
