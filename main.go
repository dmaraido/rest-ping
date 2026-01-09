package main

import (
	"net/http"

	"github.com/gin-gonic/gin"
)

func main() {
	router := gin.Default()
	router.GET("/ping", returnPong)

	router.Run("0.0.0.0:8080")
}

func returnPong(c *gin.Context) {
	c.String(http.StatusOK, "pong\n")
}
