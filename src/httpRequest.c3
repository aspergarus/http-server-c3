module http_request;

import std::collections;
import std::io;

alias Headers = List {Header};

enum HttpMethod : int
{
    GET,
    POST,
    PUT,
    DELETE,
    HEAD,
    CONNECT,
    OPTIONS,
    TRACE,
    PATCH,
    QUERY,
}

enum HttpProtocolVersion : int
{
    HTTP1_1,
    HTTP2,
    HTTP3,
}

struct HttpRequest
{
	HttpMethod method;
	HttpProtocolVersion version;
    String uri;
	Headers headers;
	String body;
}

struct Header {
	String name;
	String value;
}

fn HttpRequest parseRequest(String stringData) {
	HttpRequest request = {};
	String[] rows = stringData.split(mem, "\r\n");
	
	String[] mainParts = rows[0].split(mem, " ");
	request.method = parseMethod(mainParts[0]);
	request.uri = mainParts[1];
	request.version = parseProtocolVersion(mainParts[2]);
	
	Headers headers;
	headers.init(mem);
	int headersEndRow = 1;
	foreach (String headerRow : rows[1..]) {
		if (headerRow.trim().len == 0) {
			break;
		}

		String[] headerParts = headerRow.split(mem, ": ");

		Header header = {
			.name = headerParts[0],
			.value = headerParts[1],
		};

		headers.push(header);
		
		headersEndRow++;
	}
	request.headers = headers;

	String[] afterHeaders = rows[headersEndRow..];
	if (afterHeaders.len > 1) {
		request.body = afterHeaders[1];
	}

	return request;
}

fn void HttpRequest.print(&request)
{
	io::printfn("Method: %s, Version: %s, URI: %s, Body: %s",
		request.method, request.version, request.uri, request.body);
	foreach (Header header: request.headers) {
		io::printfn("Header(%s=%s)", header.name, header.value);
	}
}

fn HttpMethod parseMethod(String methodName) {
	// HttpMethod method;
	switch (methodName) {
		case "GET":
			return GET;
		case "POST":
			return POST;
		case "PUT":
			return PUT;
		case "DELETE":
			return DELETE;
		case "HEAD":
			return HEAD;
		case "CONNECT":
			return CONNECT;
		case "OPTIONS":
			return OPTIONS;
		case "TRACE":
			return TRACE;
		case "PATCH":
			return PATCH;
		case "QUERY":
			return QUERY;
		default:
			return GET;
	}

	// return method;
}

fn HttpProtocolVersion parseProtocolVersion(String protocolVersion) {
	switch (protocolVersion) {
		case "HTTP/1.1":
			return HTTP1_1;
		case "HTTP/2":
			return HTTP2;
		case "HTTP/2":
			return HTTP3;
		default:
			return HTTP1_1;
	}
}

enum HttpStatus : int
{
    200_OK,
	201_Created,
	202_Accepted,
	204_No_Content,
	300_Multiple_Choices,
	301_Moved_Permanently,
	302_Found,
    400_Bad_Request,
    401_Unauthorized,
	402_Payment_Required,
	403_Forbidden,
	404_Not_Found,
	405_Method_Not_Allowed,
	406_Not_Acceptable,
	408_Request_Timeout,
    500_Internal_Server_Error,
	501_Not_Implemented,
	502_Bad_Gateway,
	503_Service_Unavailable,
	504_Gateway_Timeout,
}


// HTTP/1.1 200 OK
struct HttpResponse
{
	HttpProtocolVersion version;
	HttpStatus status;
    String uri;
	Headers headers;
	String body;
}
