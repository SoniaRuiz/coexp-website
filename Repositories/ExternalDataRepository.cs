using CoExp_Web.Adapters;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

namespace CoExp_Web.Repositories
{
    /// <summary>
    /// Repository class that contains the methods to query JSON data to external WebAPIs (such as GO, REACTOME or KEGG).
    /// </summary>
    public class ExternalDataRepository
    {
        /// <summary>
        /// Property to manage the http connection
        /// </summary>
        private HttpAdapter _adapter;

        // The term becomes part of the address, so only the expected characters are accepted.
        private static readonly Regex GoTerm = new Regex(@"^GO:[0-9]+\z");
        private static readonly Regex PathwayTerm = new Regex(@"^[A-Za-z0-9_-]+\z");
        private static readonly Regex GeneName = new Regex(@"^[A-Za-z0-9][A-Za-z0-9._@-]*\z");
        private const string InvalidTerm = "Problems with web service connection. Please try again. Invalid term.";
        /// <summary>
        /// Constructor. Here we initialize class properties with a default value.
        /// </summary>
        public ExternalDataRepository(HttpAdapter adapter)
        {
            _adapter = adapter;
        }

        public async Task<string> GetInfoFromQuickGO(string goTerm)
        {
            
            if (goTerm == null || !GoTerm.IsMatch(goTerm))
                return InvalidTerm;

            var url = "https://www.ebi.ac.uk/QuickGO/services/ontology/go/terms/" + goTerm;
            //Make the request
            var response = await _adapter.GETHttpRequestJSON(url);

            //Return the response
            return response;
        }

        public async Task<string> GetInfoFromREACTOME(string reacTerm)
        {

            if (reacTerm == null || !PathwayTerm.IsMatch(reacTerm))
                return InvalidTerm;

            var url = "https://reactome.org/ContentService/data/query/" + reacTerm;
            //Make the request
            var response = await _adapter.GETHttpRequestJSON(url);

            //Return the response
            return response;
        }
        public async Task<string> GetInfoFromKEGG(string keggTerm)
        {

            if (keggTerm == null || !PathwayTerm.IsMatch(keggTerm))
                return InvalidTerm;

            var url = "http://togows.org/entry/kegg-pathway/map" + keggTerm + ".json";
            //Make the request
            var response = await _adapter.GETHttpRequestJSON(url);

            //Return the response
            return response;
        }
        public async Task<string> GetInfoFromGeneNetwork(string gene)
        {

            if (gene == null || !GeneName.IsMatch(gene))
                return InvalidTerm;

            var url = "https://www.genenetwork.nl/api/v1/gene/" + gene;
            //Make the request
            var response = await _adapter.GETHttpRequestJSON(url);

            //Return the response
            return response;
        }
        //

    }
}
