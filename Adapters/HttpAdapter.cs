using System;
using System.Diagnostics;
using System.Net.Http;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

namespace CoExp_Web.Adapters
{
    /// <summary>
    /// Class to make http requests
    /// </summary>
    public class HttpAdapter
    {
        private static readonly TimeSpan GetTimeout = TimeSpan.FromMilliseconds(1500000);
        private static readonly TimeSpan PostTimeout = TimeSpan.FromMilliseconds(2000000);

        private readonly HttpClient _client;

        public HttpAdapter(HttpClient client)
        {
            _client = client;
        }

        /// <summary>
        /// Method to make a GET http request and have a JSON as response
        /// </summary>
        /// <param name="url">URL where we want to make the request</param>
        /// <returns>Response (in JSON format) received from the URL</returns>
        public Task<string> GETHttpRequestJSON(string url)
        {
            return SendAsync(HttpMethod.Get, url, null, GetTimeout);
        }

        /// <summary>
        /// Method to make a POST http request and have a JSON as response
        /// </summary>
        /// <param name="url">URL where we want to make the request</param>
        /// <param name="postData">parameters to send in the request body</param>
        /// <returns>Response (in JSON format) received from the URL</returns>
        public Task<string> POSTHttpRequestJSON(string url, string postData = null)
        {
            return SendAsync(HttpMethod.Post, url, postData, PostTimeout);
        }

        private async Task<string> SendAsync(HttpMethod method, string url, string postData, TimeSpan timeout)
        {
            try
            {
                using var cancellation = new CancellationTokenSource(timeout);
                using var request = new HttpRequestMessage(method, url);

                if (postData != null)
                {
                    Debug.Write(postData);
                    request.Content = new StringContent(postData, Encoding.UTF8, "application/json");
                }

                using var response = await _client.SendAsync(request, cancellation.Token);
                response.EnsureSuccessStatusCode();
                return await response.Content.ReadAsStringAsync(cancellation.Token);
            }
            catch (Exception e)
            {
                return "Problems with web service connection. Please try again. " + e.Message;
            }
        }
    }
}