module simplewebserver;

import std::io;
import std::net;
import std::net::tcp;
import std::core::mem::alloc;
import http_request;

fn String getHtml(String bytes) {
	DString html;
	html.appendfn(
		"<!doctype html>"
		"<html>"
			"<head>"
				"<title>"
				"C3 Simple web server"
				"</title>"
			"</head>"
			"<body>"
			"<h1>RESPONSE FROM SERVER WITH: </h1>"
			"<p style='color:red'>%s</p>"
			"<form method='post' action='testing_post.php'>"
			"<label for='my-name'>Name</label>"
			"<input type='text' id='my-name' name='my-name' value='123'>"
			"<label for='my-num'>Number</label>"
			"<input type='number' id='my-num' name='my-num' value='321'>"
			"<input type='hidden' name='my-hidden' value='555'>"
			"<button>Run</button>"
			"</form"
			"</body>"
		"</html>"
	"", bytes);
	return html.str_view();
}

fn String getTestHttpRequest() {
	// return "TRACE / HTTP/2\n"
	// 	"Host: www.example.com\n"
	// 	"User-Agent: Mozilla/5.0\n"
	// 	"Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8\n"
	// 	"Accept-Language: en-GB,en;q=0.5\n"
	// 	"Accept-Encoding: gzip, deflate, br\n"
	// 	"Connection: keep-alive\n";
	return 
`GET /test HTTP/1.1
Host: localhost:8080
Connection: keep-alive
Cache-Control: max-age=0
sec-ch-ua: "Chromium";v="158", "Not.A/Brand";v="24", "Brave";v="158"
sec-ch-ua-mobile: ?0
sec-ch-ua-platform: "Linux"
Upgrade-Insecure-Requests: 1
User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36
Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/jxl,image/avif,image/webp,image/apng,*/*;q=0.8
Sec-GPC: 1
Sec-Fetch-Site: none
Sec-Fetch-Mode: navigate
Sec-Fetch-User: ?1
Sec-Fetch-Dest: document
Accept-Encoding: gzip, deflate, br, zstd
Accept-Language: uk;q=0.7`;
}

fn String getTestHttpRequest2() {
	// return "GET / HTTP/1.1\n"
	return "POST /api/cats HTTP/2\n"
		"Host: www.example.com\n"
		"User-Agent: Mozilla/5.0\n"
		"Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8\n"
		"Accept-Language: en-GB,en;q=0.5\n"
		"Accept-Encoding: gzip, deflate, br\n"
		"Connection: keep-alive\n"
		"\n"
		"Name=Liam+Wylie&Age=24&Formula=a%2Bb+%3D%3D+21\n";
}

fn int runTest() {
	// String request = simplewebserver::getTestHttpRequest();
	// HttpRequest httpRequest = http_request::parseRequest(request);
	// httpRequest.print();

	return 0;
}

fn int main(String[] args)
{	
	// return runTest();
	return startHttpServer();
}

fn int startHttpServer() {
	char[4096] bytes;
	TcpServerSocket? server_socket;

	server_socket = tcp::listen("0.0.0.0", 8080, 0, KEEPALIVE);

	if (catch err = server_socket) {
        io::printfn("Cannot start listen: %s", err);
        return -1;
    }

	while (1) {
		TcpSocket? client_socket = tcp::accept(&server_socket);
		if (catch err = client_socket) {
			io::printfn("Cannot accept new connection: %s", err);
			return -2;
		}

		sz? bytes_read = client_socket.read(&bytes);
		if (catch err = bytes_read) {
			io::printfn("Cannot read from input socket: %s", err);
			return -3;
		}

		String inputString = (String) bytes[0..bytes_read];

		io::printfn("----------------");
		io::printfn("***REQUEST***\n%s", inputString);
		io::printfn("----------------");
		HttpRequest request = http_request::parseRequest(inputString);
		request.print();
		io::printfn("----------------");

		String body = getHtml(inputString);
		int len = body.len;

		DString str;
		str.appendfn("HTTP/1.1 200 OK");
		str.appendfn("Content-Length: %d\n\n%s", len, body);

		String response = str.str_view();	
		// String response = "RESPONSE: ".concat(LibcAllocator, bytes);
		if (catch err = client_socket.write(response)) {
			io::printfn("Cannot write to input socker: %s", err);
			return -4;
		}

		if (catch err =client_socket.close()) {
			io::printfn("Cannot close client socket: %s", err);
			return -5;
		}
	}
}