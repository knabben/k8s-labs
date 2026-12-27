package kind

import "github.com/knabben/k8s-labs/labs/istio-security/magefiles/writter"

// DeleteKind delete an existent kind cluster
func DeleteKind(name string) error {
	return writter.Kind("delete", "cluster", "--name", name)
}
