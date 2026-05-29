param(
    [int]$SSH_PORT = 7724,
    [int]$WEB_PORT = 80,
    [switch]$EXPOSE_ARIA2
)

$portMappings = @(
    "-p", "${WEB_PORT}:80",
    "-p", "${SSH_PORT}:${SSH_PORT}"
)

if ($EXPOSE_ARIA2) {
    $portMappings += @("-p", "6800:6800")
}

docker run -d @portMappings `
    -e SSH_PORT=$SSH_PORT `
    --name "aria2_${SSH_PORT}" `
    downloader
