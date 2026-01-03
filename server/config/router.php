<?php
// router.php: Central place to register all routes

$routes = [];

function register_route($method, $path, $handler) {
    global $routes;
    $routes[] = [
        'method' => strtoupper($method),
        'path' => $path,
        'handler' => $handler
    ];
}

function dispatch_route($request_uri, $request_method) {
    global $routes;
    try {
        foreach ($routes as $route) {
            if ($route['method'] !== strtoupper($request_method)) {
                continue;
            }
            
            // Convert route path pattern to regex
            $pattern = preg_replace('/\{[a-zA-Z0-9_]+\}/', '([^/]+)', $route['path']);
            $pattern = '#^' . $pattern . '$#';
            
            if (preg_match($pattern, $request_uri, $matches)) {
                // Extract parameter names from route path
                preg_match_all('/\{([a-zA-Z0-9_]+)\}/', $route['path'], $paramNames);
                
                // Build params array
                $params = [];
                for ($i = 0; $i < count($paramNames[1]); $i++) {
                    $params[$paramNames[1][$i]] = $matches[$i + 1];
                }
                
                // Call handler with params
                call_user_func($route['handler'], $params);
                exit;
            }
        }
        http_response_code(404);
        echo json_encode([
            'status' => 'error',
            'message' => 'Endpoint not found (router)'
        ]);
        exit;
    } catch (Throwable $e) {
        error_log('API Error: ' . $e->getMessage() . "\n" . $e->getTraceAsString());
        http_response_code(500);
        echo json_encode([
            'status' => 'error',
            'message' => 'Internal server error',
            'details' => $e instanceof Exception ? $e->getMessage() : 'Unknown error'
        ]);
        exit;
    }
}
