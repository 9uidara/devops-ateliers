package tn.esprit.spring.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import tn.esprit.spring.entities.User;

// Chap4 Q30 : imports inutilisés (CrudRepository, PagingAndSortingRepository) et code commenté supprimés
@Repository
public interface UserRepository extends JpaRepository<User, Long> {

}
