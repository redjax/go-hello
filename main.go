package main

import "fmt"

func SayHello(name string) string {
	message := fmt.Sprintf("Hello, %s!", name)

	return message
}

func main() {
	message := SayHello("World")

	fmt.Println(message)
}
